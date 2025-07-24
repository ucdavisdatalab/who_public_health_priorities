"""Functions to classify World Health Assembly data using chat-based models
(such as LLaMa).
"""

import datetime as dt
from pathlib import Path

from loguru import logger
import polars as pl
from transformers import pipeline


def _write_csv(data, file, schema):
    """Write results from Llama to an open CSV file.
    """
    if data is None:
        df = pl.DataFrame(schema=schema)
    else:
        df = pl.DataFrame(data, schema=schema)
    df.write_csv(file, include_header=False)
    logger.info(f"Wrote '{file.name}'")


def _read_data(path):
    """Read WHA data.
    """
    # NOTE: eventually, we'll want to run a model on ALL rows.
    logger.info(f"Reading '{path}'")
    wha = (
        pl.scan_parquet(path)
        .filter(pl.col("id_manual") == 1)
        .select(["digest", "text"])
        .collect()
    )
    logger.info(f"\nFound {wha.shape[0]} documents.")
    return wha


def _make_system_prompt(config, category):
    """Make a system prompt for a Llama Instruct model.
    """
    topics = config["category"][category]["topics"]
    prompt = config["run"]["prompt"].format(topics=topics)

    logger.info(f"\nPrompt: {prompt}")

    return {"role": "system", "content": prompt}


def _make_out_path(config, category, date=dt.date.today().isoformat()):
    """Make the path for output.
    """
    out_path = config["output"]["path"]
    out_path = out_path.format(
        name=config["run"]["name"],
        date=date,
        category=category
    )
    return Path(out_path)


def run_llama_one_category(config, category):
    logger.info(f"Running {category}...")

    wha = _read_data(config["input"]["wha"])

    prompt = _make_system_prompt(config, category)

    # Set up the model.
    model_id = config["run"]["model_id"]
    pipe = pipeline("text-generation", model_id)

    # Set up output.
    out_path = _make_out_path(config, category)
    out_path.parent.mkdir(parents=True, exist_ok=True)

    schema = pl.Schema({
        "digest": pl.String,
        f"llama_{category}": pl.String,
    })

    # NOTE: If we wanted to check for results already computed, right here is
    # where to do it.

    with open(out_path, "a") as out_file:
        _write_csv(None, out_file, schema=schema)

        logger.info("\nProcessing documents...")
        write_every = config["run"]["write_every"]
        results = []

        # Query the model for each text.
        for i, (digest, text) in enumerate(wha.iter_rows()):
            history = pipe([prompt, {"role": "user", "content": text}])
            response = history[0]["generated_text"][-1]["content"]
            results.append((digest, response))

            # Write to disk every so often.
            if (i + 1) % write_every == 0:
                logger.info(f"Finished {i + 1} of {wha.shape[0]} documents.")
                _write_csv(results, out_file, schema=schema)
                results = []

        # Write any remaining unwritten results.
        if len(results) > 0:
            _write_csv(results, out_file, schema=schema)

    logger.info(f"Finished {category}.")


def run_llama_all_categories(config):
    logger.info("Running all categories...")
    for c in config["category"].keys():
        run_llama_one_category(config, c)
