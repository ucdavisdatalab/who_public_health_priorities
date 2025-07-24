"""Utility functions.
"""

import os
from pathlib import Path


def find_project_root(path = Path.cwd()):
    """Find the project root (top-level) directory by searching upwards for the
    first directory that contains a `.git/` or `.pixi/` subdirectory.
    """
    while True:
        if (path / ".git").is_dir() or (path / ".pixi").is_dir():
            return path
        elif path == path.parent:
            raise FileNotFoundError("Can't find project root.")

        path = path.parent


def chdir_project_root():
    """Change the working directory to the project root directory.
    """
    root = find_project_root()
    os.chdir(root)
    return root


def next_notebook_number():
    """Get the next integer number that isn't a 3-digit prefix to a notebook in
    the project's `notebooks/` directory.
    """
    root = find_project_root()
    ipynbs = (root / "notebooks/").glob("**/*.ipynb")
    ipynbs = (p for p in ipynbs if ".ipynb_checkpoints/" not in str(p))
    nums = (p.name.split("_", 1)[0] for p in ipynbs)
    nums = (_try_cast_int(x) for x in nums if len(x) == 3)
    return max(*nums) + 1


def _try_cast_int(x, default=0):
    try:
        return int(x)
    except ValueError:
        return default
