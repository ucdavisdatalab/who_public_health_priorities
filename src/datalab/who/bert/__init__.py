"""Train and predict topic categories with BERT models.
"""

import datetime as dt
from pathlib import Path

from datasets import Dataset
import evaluate
from loguru import logger
import numpy as np
import polars as pl
import sklearn.metrics as skl_metrics
import transformers
from transformers import (
    AutoTokenizer,
    AutoModelForSequenceClassification,
    TrainingArguments,
    Trainer,
    EarlyStoppingCallback,
    pipeline
)


def read_data(path, category, only_annotated = False):
    """Read WHA data.
    """
    logger.info(f"Reading '{path}'")
    wha = pl.scan_parquet(path)

    if only_annotated:
        # NOTE: Filter to only the rows with annotations, so that we can train
        # and evaluate the result.
        wha = wha.filter(
            pl.col("id_manual") == 1,
            pl.col(category).is_not_null()
        )

    wha = wha.select("digest", "text", labels = category).collect()
    logger.info(f"\nFound {wha.shape[0]} documents.")

    return wha


def split_train_test_validation(
    dataset,
    seed,
    train_size = 0.7,
    validation_size = 0.15
):
    dataset = Dataset.from_polars(dataset)

    # Set up a random number generator.
    rng = np.random.default_rng(seed)

    subsets = dataset.train_test_split(
        train_size = train_size,
        generator = rng
    )
    train_set = subsets["train"]  # 70% of original dataset
    remaining = subsets["test"]   # 30% of original dataset

    # Rescale validation set size to remaining data.
    validation_size = validation_size / (1 - train_size)
    subsets = remaining.train_test_split(
        test_size = validation_size,
        generator = rng
    )
    # The validation set is evaluated during fine-tuning (early stopping and
    # choice of best model). The test set is held out for final predictions.
    validation_set = subsets["test"]  # 15% of original dataset
    test_set = subsets["train"]       # 15% of original dataset

    logger.info(f"Training set contains {len(train_set)} documents.")
    logger.info(f"Validation set contains {len(validation_set)} documents.")
    logger.info(f"Test set contains {len(test_set)} documents.")

    return {"train": train_set, "test": test_set, "validation": validation_set}


def make_compute_metrics():
    accuracy_metric = evaluate.load("accuracy")
    f1_metric = evaluate.load("f1")

    def compute_metrics(evaluations):
        """Compute metrics for a set of predictions.

        Parameters
        ----------
        evaluations : tuple
            Model logits/label for each text and texts' true labels

        Returns
        -------
        scores : dict
            The metric scores
        """
        # Split the model logits from the true labels
        logits, references = evaluations

        # Find the model prediction with the maximum value
        predictions = np.argmax(logits, axis = 1)

        # Calculate the scores
        accuracy = accuracy_metric.compute(
            predictions = predictions, references = references
        )
        f1 = f1_metric.compute(
            predictions = predictions,
            references = references,
            average = "weighted"
        )

        # Wrap up the scores and return them for display during logging
        scores = {"accuracy": accuracy["accuracy"], "f1": f1["f1"]}

        return scores

    return compute_metrics


def format_path(
    path,
    date = dt.date.today(),
    **kwargs,
):
    """Format a string and return it as a path.
    """
    path = path.format(
        date = date,
        **kwargs
    )
    return Path(path)


def finetune_one_category(config, category):
    logger.info(f"Fine-tuning {category}...")

    # This sets the random seed for NumPy, PyTorch, etc. We use a different
    # seed for the train/test/validation split so that we can reproduce it in
    # other contexts.
    transformers.set_seed(config["seed"])

    wha = read_data(config["input"]["wha"], category, only_annotated = True)
    wha_subsets = split_train_test_validation(wha, config["split"]["seed"])
    train_set = wha_subsets["train"]
    validation_set = wha_subsets["validation"]

    # Set up output directory.
    output_dir = format_path(
        config["output"]["model_dir"],
        name = config["name"],
        category = category
    )
    output_dir.mkdir(parents = True, exist_ok = True)

    # STEP 3: Model Preparation
    # Load model to fine tune; specify binary category.
    model_id = config["model_id"]
    logger.info(f"Loading '{model_id}'...")

    tokenizer = AutoTokenizer.from_pretrained(model_id)

    def tokenize(examples):
        tokenized = tokenizer(examples["text"], truncation = True)
        return tokenized

    train_set = train_set.map(
        tokenize,
        batched = True,
        remove_columns = ["digest"]
    )
    validation_set = validation_set.map(
        tokenize,
        batched = True,
        remove_columns = ["digest"]
    )

    model = AutoModelForSequenceClassification.from_pretrained(
        model_id,
        num_labels = 2
    )

    # Make the class labels easy to read.
    model.config.id2label = {0: "0", 1: category}
    model.config.label2id = {"0": 0, category: 1}

    # STEP 4: Fine-Tuning The Model
    hyper = config["finetune"]["hyperparameters"]
    if "warmup_steps" not in hyper:
        hyper["warmup_steps"] = round(
            len(train_set)
            / hyper["per_device_train_batch_size"]
            * hyper["num_train_epochs"]
            * 0.1
        )
    logger.info(hyper)

    training_args = TrainingArguments(
        output_dir = output_dir,
        **hyper,
        logging_steps = 100,
        eval_strategy = "epoch",
        save_strategy = "epoch",
        load_best_model_at_end = True,
        metric_for_best_model = "loss",
        save_total_limit = 3
    )

    trainer = Trainer(
        model = model,
        processing_class = tokenizer,
        # NOTE: Defaults to DatasetCollatorWithPadding
        args = training_args,
        train_dataset = train_set,
        eval_dataset = validation_set,
        compute_metrics = make_compute_metrics(),
        callbacks = [EarlyStoppingCallback(early_stopping_patience = 3)]
    )

    # Fine tune the model for classifying the specified `category`.
    # WARNING: significant computing time required.
    logger.info("\nTraining...")
    trainer.train()

    # Save final model (include category in the filename).
    model_path = output_dir / f"{category}"
    trainer.save_model(str(model_path))
    logger.info(f"\nWrote '{model_path}'")
    logger.info(f"Finished fine-tuning {category}.")

    # Predict on the test set.
    logger.info("Loading final model...")
    classifier = pipeline("text-classification", model = model_path)

    logger.info("Predicting on test set...")
    test_set = wha_subsets["test"].to_polars()
    texts = test_set["text"].to_list()
    predictions = classifier(texts, truncation = True)
    logger.info("Finished predicting.")

    predictions = pl.DataFrame(predictions).select(
        pl.col("label")
            .replace_strict(classifier.model.config.label2id)
            .alias(f"model_{category}"),
        "score"
    )

    results = pl.concat([test_set, predictions], how = "horizontal")
    results = results.rename({"labels": category}).drop("text")

    path = output_dir / "test_set_predictions.parquet"
    results.write_parquet(path)
    logger.info(f"Wrote '{path}'")

    perf_stats = skl_metrics.precision_recall_fscore_support(
        results[category],
        results[f"model_{category}"],
        average = "binary"
    )
    logger.info((
        "Precision = {:.2f}\n"
        "Recall = {:.2f}\n"
        "F1 = {:.2f}\n\n"
        ).format(*perf_stats)
    )

    logger.info(f"Finished {category}.")


def predict_one_category(config, category):
    logger.info(f"Predicting for {category}...")

    wha = read_data(config["input"]["wha"], category, only_annotated = False)

    # Set up output directory.
    output_path = format_path(
        config["output"]["path"],
        name = config["name"],
        category = category
    )
    output_path.parent.mkdir(parents = True, exist_ok = True)

    # Reconstruct path to model.
    model_path = format_path(
        config["output"]["model_dir"],
        name = config["name"],
        category = category
    )
    model_path = str(model_path / f"{category}")

    # Predict on the dataset.
    logger.info("Loading final model...")
    classifier = pipeline("text-classification", model = model_path)

    logger.info("Predicting on dataset...")
    texts = wha["text"].to_list()
    predictions = classifier(texts, truncation = True)
    logger.info("Finished predicting.")

    predictions = pl.DataFrame(predictions).select(
        pl.col("label")
            .replace_strict(classifier.model.config.label2id)
            .alias(f"model_{category}"),
        "score"
    )

    results = pl.concat([wha, predictions], how = "horizontal")
    results = results.rename({"labels": category}).drop("text")

    results.write_parquet(output_path)
    logger.info(f"Wrote '{output_path}'")

    logger.info(f"Finished {category}.")
