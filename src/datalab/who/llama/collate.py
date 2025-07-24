"""Concatenate and preprocess predictions from Llama models.
"""

from pathlib import Path

import polars as pl


def read_llama_csv(path):
    # Check for a header.
    data = pl.read_csv(path, has_header=False)
    if data[0, 0] == "digest":
        data.columns = data.row(0)
        data = data[1:, :]
    else:
        category = Path(path).stem
        data.columns = ["digest", f"llama_{category}"]

    return data


def read_all_llama_csvs(path):
    match path:
        case list(paths):
            pass
        case _:
            paths = sorted(Path(path).glob("*.csv"))

    data = (read_llama_csv(p) for p in paths)
    data = pl.concat(data, how="align")
    indicators = data.select(
        pl.col("^llama.*$")
        .str.to_lowercase()
        .str.head(3)
        .str.strip_chars(" \n.,")
        .replace_strict(
            {"no": 0, "yes": 1}, default=None, return_dtype=pl.Int8
        )
    )

    data = data.rename(lambda x: x + "_raw" if x.startswith("llama") else x)
    return pl.concat([data, indicators], how="horizontal")
