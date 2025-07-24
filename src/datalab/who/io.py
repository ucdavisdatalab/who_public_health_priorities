"""Input/output functions for data.
"""

from datetime import datetime
from pathlib import Path
import tomllib

import polars as pl


WHA_CSV_SCHEMA_v01 = pl.Schema({
    "raw_text": pl.String,
    "id_num": pl.UInt64,
    "filename": pl.String,
    "representative_from": pl.String,
    "on_behalf_of": pl.String,
    "text": pl.String,
    "source": pl.String,
    "id_manual": pl.Int64,
    "id_infectious": pl.Int64,
    "id_medaccess": pl.Int64,
    "id_universal": pl.Int64,
    "id_intellectual": pl.Int64,
    "id_nutrition": pl.Int64,
    "id_tobaccoalcohol": pl.Int64,
})


WHA_CSV_SCHEMA_v02 = pl.Schema({
    "num": pl.UInt64,
    "source": pl.String,
    "id_num": pl.String,
    "source_num": pl.String,
    "year": pl.UInt64,
    "representative_from": pl.String,
    "text": pl.String,
    "id_manual": pl.Int64,
    "id_infectious": pl.Int64,
    "id_medaccess": pl.Int64,
    "id_universal": pl.Int64,
    "id_intellectual": pl.Int64,
    "id_nutrition": pl.Int64,
    "id_tobaccoalcohol": pl.Int64,
    "id_noncommunicable": pl.Int64,
})


def read_toml(path):
    """Read a TOML file.

    Parameters
    ----------
    path
        Path to the TOML file to read.
    """
    with open(path, "rb") as f:
        return tomllib.load(f)


def read_wha_csv(
    path: Path | str,
    schema: pl.Schema = WHA_CSV_SCHEMA_v01,
):
    """Read a labeled World Health Assembly CSV.

    Parameters
    ----------
    path
        Path to the CSV file to read.
    schema
        Schema for the CSV file.

    Returns
    -------
    The data as a data frame.
    """
    data = pl.read_csv(path, schema = schema)
    # Strip whitespace.
    data = data.with_columns(pl.col("representative_from").str.strip_chars())
    return data


def read_all_wha_csv(
    path: Path | str | list[Path] | list[str],
    schema: pl.Schema = WHA_CSV_SCHEMA_v01,
    categorical_columns: list[str] = ["representative_from", "source"]
) -> pl.DataFrame:
    """Read a collection of labeled World Health Assembly CSVs.

    Parameters
    ----------
    path
        Path to the directory containing CSV files to read.
    schema
        Schema for the CSV file.
    categorical_columns
        Names of columns to cast to categorical.

    Returns
    -------
    The data as a single, combined data frame.
    """
    # Check whether this is a list of paths or a single path to a directory.
    match path:
        case list(paths):
            pass
        case _:
            paths = sorted(Path(path).glob("*.csv"))

    wha = pl.concat(read_wha_csv(p, schema) for p in paths)
    wha = wha.with_columns(pl.col(categorical_columns).cast(pl.Categorical))
    return wha


def datetime_now(timespec: str = "seconds", time_sep: str = "") -> str:
    """Get the current local datetime in ISO 8601 format.
    """
    now = datetime.now().isoformat(timespec = timespec)
    if time_sep == ":":
        return now
    else:
        return now.replace(":", time_sep)
