"""Utilities for the package's command line interface.
"""

import polars as pl


def repr_dataframe_vertical(row, **kwargs):
    """Get vertical string representation of a data frame row.

    Parameters
    ----------
    row : polars.DataFrame
        A data frame, typically with only one row, to represent.
    **kwargs
        Additional arguments to `polars.Config` to control the representation.

    Returns
    -------
    A vertical string representation of the data frame.
    """
    kwargs.setdefault("set_tbl_hide_dataframe_shape", True)
    kwargs.setdefault("set_tbl_hide_column_data_types", True)

    with pl.Config(**kwargs):
        return repr(row.unpivot())
