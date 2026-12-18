---
jupyter:
  jupytext:
    formats: ipynb,md
    text_representation:
      extension: .md
      format_name: markdown
      format_version: '1.3'
      jupytext_version: 1.17.2
  kernelspec:
    display_name: Python 3 (ipykernel)
    language: python
    name: python3
---

# Class-Balanced Random Forests
_2025-05-16_

The purpose of this notebook is to fit the random forest models for the WHA
minutes data with class-balancing. The class-balancing hyperparameters will be
selected by cross-validation.

```python
import datetime as dt
from pathlib import Path
import pprint

import numpy as np
import polars as pl
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_extraction.text import TfidfVectorizer
import sklearn.model_selection as sel
from sklearn.model_selection import GridSearchCV, StratifiedKFold
from sklearn.pipeline import Pipeline

import datalab.who.io as io
import datalab.who.utils as utils
```

```python
utils.chdir_project_root()
```

```python
# Read the data set.
data_path = [
    "data/processed/WHA69to76_topic_manual.csv"
]
wha = io.read_all_wha_csv(data_path, io.WHA_CSV_SCHEMA_v02)
wha = wha.filter(pl.col("id_manual") == 1)
wha.glimpse()
```

```python
def nested_cv_estimate(
    data,
    label,
    grid = {
        "tfidf__ngram_range": [(1, 1), (2, 2)],
        "random_forest__min_weight_fraction_leaf": np.linspace(0, 0.5, 11),
    },
    cache = ".cache/",
    verbose = False,
    random_state = None,
):
    # Set up random state.
    if random_state is None:
        seed = 0
        rng = rp.random.RandomState(0)
    elif isinstance(random_state, int):
        seed = random_state
        rng = np.random.RandomState(random_state)
    else:
        seed = None
        rng = random_state

    inner_seed = rng.randint(1_000_000)
    outer_seed = rng.randint(1_000_000)

    # Remove unannotated rows & rows where label is missing.
    data = data.filter(pl.col(label).is_not_null())

    if verbose:
        print(f"{label=}")
        n = data.shape[0]
        ns = data[label].value_counts()
        with pl.Config(
            tbl_formatting = "NOTHING",
            tbl_hide_column_data_types=True,
            tbl_hide_dataframe_shape=True,
        ):
            print(f"{n=}\n{ns}")
        print("grid=")
        pprint.pp(grid)

    # Set up the modeling pipeline.
    vectorizer = TfidfVectorizer()
    model = RandomForestClassifier(
        class_weight="balanced",
        random_state=rng,
    )
    pipeline = Pipeline([
        ("tfidf", vectorizer),
        ("random_forest", model)
    ], memory = cache)

    # Set up nested cross-validation to select hyperparameters (inner) and
    # estimate performance (outer).
    inner_cv = StratifiedKFold(
        n_splits=5,
        shuffle=True,
        random_state=inner_seed,
    )
    outer_cv = StratifiedKFold(
        n_splits=10,
        shuffle=True,
        random_state=outer_seed,
    )

    grid_search = GridSearchCV(pipeline, grid, cv=inner_cv, scoring = "f1")

    scores = sel.cross_validate(
        grid_search,
        X=data["text"],
        y=data[label],
        cv=outer_cv,
        scoring=["precision", "recall", "f1"],
    )

    scores["label"] = label
    scores["timestamp"] = dt.datetime.now().isoformat()
    scores["seed"] = seed
    scores["inner_seed"] = inner_seed
    scores["outer_seed"] = outer_seed
    return scores
```

```python
#labels = [
#    x for x in wha.columns
#    if x.startswith("id_") and x not in ["id_num", "id_manual"]
#]
labels = ["id_tobaccoalcohol", "id_noncommunicable"]

out_dir = Path("data/processed/random_forest/")
out_dir.mkdir(exist_ok=True, parents=True)

for label in labels:
    scores = nested_cv_estimate(wha, label, verbose=True, random_state = 3125)

    # Print the averaged scores.
    precision = scores["test_precision"].mean()
    recall = scores["test_recall"].mean()
    f1 = scores["test_f1"].mean()
    print(f"Precision = {precision:.2f}, Recall = {recall:.2f}, F1 = {f1:.2f}")

    # Save the scores.
    out_path = out_dir / f"2025-05-17_scores_{label}.npz"
    np.savez_compressed(out_path, **scores)
    print(f"Wrote '{out_path}'")
```

```python

```
