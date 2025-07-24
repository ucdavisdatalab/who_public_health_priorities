"""Preprocess the World Health Assembly data.
"""

import argparse
from pathlib import Path

import polars as pl

from datalab.who.utils.hash import sha256_digest
import datalab.who.io as io


def main(path, out_path, new_schema):
    # Read the data.
    print(f"Reading '{path}'")
    path = Path(path)
    if path.is_file():
        # Only read this file.
        path = [path]

    if new_schema:
        wha = io.read_all_wha_csv(path, io.WHA_CSV_SCHEMA_v02)
    else:
        wha = io.read_all_wha_csv(path, io.WHA_CSV_SCHEMA_v01)

    # Compute hash for each text.
    wha = wha.with_columns(
        pl.col("text").map_elements(sha256_digest, return_dtype = pl.String)
        .alias("digest")
    )

    # Write the data to Parquet.
    if out_path is None:
        now = io.datetime_now()
        out_path = Path(
            f"outputs/wha_text_prep/topic_manual/{now}_preprocessed.parquet"
        )
    out_path.parent.mkdir(parents = True, exist_ok = True)
    wha.write_parquet(out_path)
    print(f"Wrote '{out_path}'")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("path", help = "path to data directory", type = Path)
    parser.add_argument(
        "-o", "--out-path", help = "path to write output", type = Path
    )
    parser.add_argument(
        "--new-schema", help = "whether to use the new schema for the data",
        action = "store_true"
    )

    args = parser.parse_args()
    main(**vars(args))
