"""Executable module to classify World Health Assembly data using chat-based
models (such as LLaMa).
"""

import argparse
from pathlib import Path

from loguru import logger

import datalab.who.io as io
from datalab.who.llama import run_llama_one_category, run_llama_all_categories
from datalab.who.utils.logging import use_loguru


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument(
        metavar="config", help="path to TOML configuration file",
        type=Path, dest="config_path"
    )
    parser.add_argument(
        "-c", "--category", help="category to model", default=None
    )

    args = parser.parse_args()

    # Set up logging.
    use_loguru()
    log_path = Path("logs/datalab.who.llama/{time:YYYY-MM-DD}.log")
    logger.add(log_path, level="DEBUG")

    # Read the config.
    config_path = args.config_path
    logger.info(f"\nReading '{config_path}'")
    config = io.read_toml(config_path)

    if args.category is None:
        run_llama_all_categories(config)
    else:
        run_llama_one_category(config, args.category)
