---
jupyter:
  jupytext:
    formats: ipynb,md
    text_representation:
      extension: .md
      format_name: markdown
      format_version: '1.3'
      jupytext_version: 1.19.3
  kernelspec:
    display_name: Python 3 (ipykernel)
    language: python
    name: python3
---

# #40: Results from Gemma4 3-shot Classification

_2026-06-15_

This notebook contains results from running `google/gemma-4-31B-it` as a
classifier on the WHA data.

```python
import polars as pl
import sklearn.metrics as metrics

from datalab.who.llm.collate import read_all_predictions_csvs
import datalab.who.utils as utils
```

```python
utils.chdir_project_root()
utils.next_notebook_number()
```

## Read the Data

```python
wha = (
    pl.scan_parquet("outputs/wha_text_prep/topic_manual/2025-06-12T192908_preprocessed.parquet")
    .filter(pl.col("id_manual") == 1)
    .collect()
)
```

```python
preds = read_all_predictions_csvs("outputs/2026-06-12_gemma4_3shot_large/")
```

```python
data = pl.concat([wha, preds], how="align")
```

Check for documents where the model did not return a clear classification:

```python
data.filter(pl.any_horizontal(pl.col("^model_.*$").is_null()))
```

## Compute Performance

```python
def cross_tabulate(data, col1, col2, ignore_null=True):
    if ignore_null:
        data = data.filter(pl.all_horizontal(pl.col([col1, col2]).is_not_null()))
    return data.pivot(col2, index=col1, values=col2, aggregate_function="len")
```

```python
data.shape
```

```python
cols = data.columns[8:15]
cols
```

```python
for col in cols:
    col_y = col
    col_yhat = f"model_{col_y}"
    ys = data.select(pl.col([col_y, col_yhat])).filter(pl.all_horizontal(pl.all().is_not_null()))
    y = ys[col_y]
    yhat = ys[col_yhat]

    print(cross_tabulate(data, col_y, col_yhat))

    print((
        "Precision = {:.2f}\n"
        "Recall = {:.2f}\n"
        "F1 = {:.2f}\n\n"
        ).format(
            *metrics.precision_recall_fscore_support(y, yhat, average = "binary")
        )
    )
```

```python
def print_disagreement(col, start=0, stop=None):
    if stop is None:
        stop = start + 10

    wrong = data.filter(pl.col(col) != pl.col(f"model_{col}"))
    for w, truth in wrong[start:stop, ["text", col]].iter_rows():
        print(f"⮟-⮟-⮟ {truth=}")
        print(w)
```

```python
print_disagreement("id_universal")
```

```python
print_disagreement("id_intellectual")
```

```python

```
