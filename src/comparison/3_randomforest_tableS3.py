"""Table S3
Precision, recall and F1 for the random forest (TF-IDF) topic classifiers (supplementary material).

Reads the nested cross-validation scores saved by notebooks/random-forest-balanced.ipynb
(data/processed/random_forest/2025-05-17_scores_id_<topic>.npz). Each file holds the scores
from the 10 outer folds; the table reports their means. F1 is the mean of the per-fold F1
scores, not recomputed from the mean precision and recall.
"""

import os
from pathlib import Path

import numpy as np

# NOTE: Change directory to wherever this project is saved.
os.chdir(os.path.expanduser("~/who_public_health_priorities/"))

score_dir = Path("data/processed/random_forest")

# Topic rows, in the order shown in Table S3
topic_labels = {
    "id_infectious": "Infectious Disease",
    "id_noncommunicable": "Noncommunicable Disease",
    "id_medaccess": "Access to Medicine",
    "id_universal": "Universal Healthcare",
    "id_intellectual": "Intellectual Property",
    "id_nutrition": "Nutrition",
    "id_tobaccoalcohol": "Tobacco & Alcohol",
}

# --- 1. Mean of the outer-fold scores for each topic

rows = []
for topic, label in topic_labels.items():
    scores = np.load(score_dir / f"2025-05-17_scores_{topic}.npz")
    rows.append((
        label,
        scores["test_precision"].mean(),
        scores["test_recall"].mean(),
        scores["test_f1"].mean(),
    ))

# --- 2. Table S3

print(f"{'Topic':<25}{'Precision':>10}{'Recall':>8}{'F1':>6}")
for label, p, r, f1 in rows:
    print(f"{label:<25}{p:>10.2f}{r:>8.2f}{f1:>6.2f}")

# LaTeX version for the supplementary material
tex = [
    r"\begin{table}",
    r"\centering",
    r"\caption{Precision, Recall and F1 Scores for Topic Classification Task using Random Forest "
    r"with Nested Cross Validation (10-fold outer, 5-fold inner)}",
    r"\begin{tabular}{lrrr}",
    r"\toprule",
    r"Topic & Precision & Recall & F1 Score\\",
    r"\midrule",
]
for label, p, r, f1 in rows:
    tex_label = label.replace("&", r"\&")
    tex.append(f"{tex_label} & {p:.2f} & {r:.2f} & {f1:.2f}" + r"\\")
tex += [r"\bottomrule", r"\end{tabular}", r"\end{table}"]

Path("figures/tableS3.tex").write_text("\n".join(tex) + "\n")
print("\n".join(tex))
