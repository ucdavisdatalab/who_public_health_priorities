"""Executable module to classify World Health Assembly data using BERT models.
"""

import argparse
from pathlib import Path

from loguru import logger

from datalab.who.bert import finetune_one_category, predict_one_category
import datalab.who.io as io
from datalab.who.utils.logging import use_loguru


CATEGORIES = [
    "id_infectious",
    "id_medaccess",
    "id_universal",
    "id_intellectual",
    "id_nutrition",
    "id_tobaccoalcohol",
    "id_noncommunicable"
]


if __name__ == "__main__":
    # FIXME: add mode to fine-tune the model.
    parser = argparse.ArgumentParser()
    parser.add_argument(
        metavar="config", help="path to TOML configuration file",
        type=Path, dest="config_path"
    )
    parser.add_argument(
        "--finetune", help="fine-tune the model", action="store_true"
    )
    parser.add_argument(
        "-c", "--category", help="category to model", default=None
    )

    args = parser.parse_args()

    # Set up logging.
    use_loguru()
    log_path = Path("logs/datalab.who.bert/{time:YYYY-MM-DD}.log")
    logger.add(log_path, level="DEBUG")

    # Read the config.
    config_path = args.config_path
    logger.info(f"\nReading '{config_path}'")
    config = io.read_toml(config_path)

    action = finetune_one_category if args.finetune else predict_one_category
    if args.category is None:
        for c in CATEGORIES:
            action(config, c)
    else:
        action(config, args.category)
