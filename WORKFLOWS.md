# Workflows

```
notebooks/             Notebooks for LLM & random forest classifiers.
src/
├── bert_roberta/      Code to classify WHA documents by category.
├── datalab/
│   └── who/           Our package.
├── interp/            Code to generate interpretability results & figures.
└── text_prep/         Code to prepare WHA/industry docs for analysis.
```

Documentation for specific files within a workflow is inside of those files.
For modules in our `datalab.who` package, you can also use Python's built-in
`help` function after importing the package.

As explained in `README.md`, we use Pixi to manage our Python environments. See
that file for more details. We do not use an environment manager for R, but our
code requires the following packages:

```R
# From tidyverse: "dplyr", "ggplot2", "purrr", "readr", "stringr"
install.packages(c("tidyverse", "uwot"))
```

All Python modules, `.py` files, and `.R` files are designed to be run at the
root (top-level) of this repository. All notebooks are designed to run in
place. Occasionally, it might be necessary to set the working directory at the
beginning of a script; we've added a `NOTE` comment for most of these cases.


## Text Prep

We use this workflow to convert the raw PDF documents into CSVs that are ready
for classification and analysis.

Use the default Pixi environment (e.g., `pixi run ...`) to run this workflow.

<details>
<summary>Click to view diagram</summary>

```mermaid
graph TD;

raw_pdfs@{shape: bow-rect, label: "data/raw/*.pdf"};
raw_txts@{shape: bow-rect, label: "data/interim/text_prep/*.txt"};
raw_csvs@{shape: bow-rect, label: "data/interim/text_prep/*.csv"};
manual_csvs_blank@{shape: bow-rect, label: "data/interim/text_prep/*_topic_manual.csv"};
manual_csvs@{shape: bow-rect, label: "data/interim/text_prep/*_topic_manual.csv"};
WHA69to76_manual@{shape: bow-rect, label: "data/processed/WHA69to76_topic_manual.csv"};

x1_wha_extract@{label: "1_wha_extract.py"};
raw_pdfs --> x1_wha_extract --> raw_txts;
raw_txts --> x1_wha_extract --> raw_csvs;

2_wha_sample@{label: "2_wha_sample.R"};
raw_csvs --> 2_wha_sample --> manual_csvs_blank;

manual_labeling@{shape: trap-t, label: "Manual Labeling"};
manual_csvs_blank --> manual_labeling --> manual_csvs;

3_wha_combine_clean@{label: "3_wha_combine_clean.R"};
manual_csvs --> 3_wha_combine_clean --> WHA69to76_manual;
```

</details>


## BERT & RoBERTa Classifiers

We use this workflow to classify the prepared documents into our predefined
categories with:

1. BERT embeddings as features
2. RoBERTa embeddings as features

Use the `cpu` or `gpu` Pixi environment (e.g., `pixi run -e cpu ...`) to run
this workflow, depending on whether or not your computer has a CUDA-compatible
GPU. Running this workflow with a GPU is substantially faster than without.

<details>
<summary>Click to view diagram</summary>

```mermaid
graph TD;

subgraph "Labelled Data"
    WHA69to76_manual@{shape: bow-rect, label: "data/processed/WHA69to76_topic_manual.csv"};
end

subgraph "RoBERTa Classifier"
    roberta_models@{shape: fr-rect, label: "models/roberta_*/"};
    roberta_preds@{shape: bow-rect, label: "data/interim/roberta/WHA69to76_roberta_classify_output_*.csv"};
    WHA69to76_roberta@{shape: bow-rect, label: "data/processed/WHA69to76_roberta_topic_DONE.csv"};

    1_wha_roberta_finetune@{label: "1_wha_roberta_finetune.py"};
    WHA69to76_manual --> 1_wha_roberta_finetune --> roberta_models;
    roberta_models --> 1_wha_roberta_finetune --> roberta_preds;

    3_combine-topics-RoBERTa@{label: "3_combine-topics-RoBERTa.R"};
    roberta_preds --> 3_combine-topics-RoBERTa --> WHA69to76_roberta;
    WHA69to76_manual --> 3_combine-topics-RoBERTa;
end

subgraph "BERT Classifier"
    bert_models@{shape: fr-rect, label: "models/bert_*/"};
    bert_preds@{shape: bow-rect, label: "data/interim/bert/WHA69to76_bert_classify_output_*.csv"};
    WHA69to76_bert@{shape: bow-rect, label: "data/processed/WHA69to76_bert_topic_DONE.csv"};

    2_wha_bert_finetune@{label: "2_wha_bert_finetune.py"};
    WHA69to76_manual --> 2_wha_bert_finetune --> bert_models;
    bert_models --> 2_wha_bert_finetune --> bert_preds;

    4_combine-topics-BERT@{label: "4_combine-topics-BERT.R"};
    bert_preds --> 4_combine-topics-BERT --> WHA69to76_bert;
    WHA69to76_manual --> 4_combine-topics-BERT;
end
```

</details>


## LLM & Random Forest Classifiers

We use this workflow to classify the prepared documents into our predefined
categories with:

1. A large language model (such as Llama 3.2)
2. TF-IDF embeddings as features in a random forest

Use the `cpu` or `gpu` Pixi environment (e.g., `pixi run -e cpu ...`) to run
this workflow, depending on whether or not your computer has a CUDA-compatible
GPU. Running the LLM (but not random forest) part of this workflow with a GPU
is substantially faster than without.

Run the Python modules `datalab.who.*` in this workflow with `python -m`. For
example:

```
pixi run -e gpu python -m datalab.who.llm configs/2025-06-13_llama32.toml
```

<details>
<summary>Click to view diagram</summary>

```mermaid
graph TD;

subgraph "Labelled Data"
    WHA69to76_manual@{shape: bow-rect, label: "data/processed/WHA69to76_topic_manual.csv"};
end

subgraph "Preprocessing"
    wha_pre@{shape: bow-rect, label: "data/interim/2025-06-12T192908_preprocessed.parquet"};

    preprocess[datalab.who.preprocess];
    WHA69to76_manual -->|Using datalab.who.io| preprocess --> wha_pre;
end

subgraph "LLM"
    llama_config@{shape: doc, label: "configs/2025-06-13_llama32.toml"};
    llama_preds@{shape: bow-rect, label: "data/processed/llama32/*.csv"};

    llama[datalab.who.llm];
    wha_pre -.-> llama_config --> llama --> llama_preds;

    nb022@{shape: doc, label: "llama-results.ipynb"};
    llama_preds -->|Using datalab.who.llm.collate| nb022;
end

subgraph "Random Forest"
    rf_balanced_preds@{shape: bow-rect, label: "data/processed/random_forest/*.npz"};

    rf_balanced@{shape: doc, label: "random-forest-balanced.ipynb"};
    WHA69to76_manual -->|Using datalab.who.io| rf_balanced --> rf_balanced_preds;
end
```

</details>


## Interpretability

We use this workflow to try to interpret the behavior of the RoBERTa
classifier.

Use the `topicgpt` Pixi environment (e.g., `pixi run -e topicgpt ...`) to run
this workflow. We've only tested this environment on a computer with a
CUDA-compatible GPU.

<details>
<summary>Click to view diagram</summary>

```mermaid
graph LR;

subgraph "Inputs"
    WHA69to76@{shape: bow-rect, label: "data/processed/bert_roberta/WHA69to76_roberta_topic_DONE.csv"};
    config@{shape: bow-rect, label: "configs/topicgpt/config.yml"};
    roberta_models@{shape: fr-rect, label: "models/roberta_*/"};
end

%%subgraph "Additional Labelled Data"
%%    WHA58to68@{shape: bow-rect, label: "WHA_minutes/classify_output/WHA58to68_topic_DONE3.csv"};
%%end

subgraph "Figures 6 & 7"
    random_rows@{shape: bow-rect, label: "data/interim/roberta_interp/5-5-25randomRows_2016.csv"};
    row_csvs@{shape: bow-rect, label: "data/processed/roberta_interp/*/row_###.csv"};
    IG_summary_csvs@{shape: bow-rect, label: "data/processed/ig/IG_summary_*.csv"};

    1a_IG_generate@{shape: doc, label: "1a_IG_generate.ipynb"};
    WHA69to76 --> 1a_IG_generate --> random_rows;
    random_rows --> 1a_IG_generate --> row_csvs;

    1b_IG_summarize@{label: "1b_IG_summarize.R"};
    row_csvs --> 1b_IG_summarize --> IG_summary_csvs;
    IG_summary_csvs --> 1b_IG_summarize --> fig3[/Figure 6/];
    1b_IG_summarize --> fig4[/Figure 7/];
end

subgraph "Figure 5"
    2_descriptive@{label: "2_descriptive.R"};
    WHA69to76 --> 2_descriptive --> fig2[/Figure 5/];
end

subgraph "Figure 8"
    infectious_csv@{shape: bow-rect, label: "data/interim/topicgpt/id_infectious_2016.csv"};
    infectious_jsonl@{shape: bow-rect, label: "data/interim/topicgpt/id_infectious_2016.jsonl"};
    infectious_sample_jsonl@{shape: bow-rect, label: "data/interim/topicgpt/id_infectious_sample_2016.jsonl"};
    assignment_corrected_jsonl@{shape: bow-rect, label: "data/interim/topicgpt/assignment_corrected.jsonl"};
    assignment_corrected@{shape: bow-rect, label: "data/processed/topicgpt/assignment_corrected.csv"};

    3a_subtopics_generate@{shape: doc, label: "3a_subtopics_generate.ipynb"};
    config --> 3a_subtopics_generate;
    WHA69to76 --> 3a_subtopics_generate;
    infectious_csv --> 3a_subtopics_generate --> infectious_csv;
    assignment_corrected_jsonl --> 3a_subtopics_generate --> assignment_corrected_jsonl;
    3a_subtopics_generate --> assignment_corrected;
    3a_subtopics_generate --> infectious_jsonl;
    3a_subtopics_generate --> infectious_sample_jsonl;

    3b_subtopicsPlot@{label: "3b_subtopicsPlot.R"};
    assignment_corrected --> 3b_subtopicsPlot;
    WHA69to76 --> 3b_subtopicsPlot --> fig5[/Figure 8/];
end

subgraph "Figure 10, S2"
    embeddings_csvs@{shape: bow-rect, label: "data/processed/roberta_embed/*_embeddings.csv"}

    4a_robertaEmbeddings@{shape: doc, label: "4a_robertaEmbeddings.ipynb"};
    %%WHA58to68 --> 4a_robertaEmbeddings;
    WHA69to76 --> 4a_robertaEmbeddings;
    roberta_models --> 4a_robertaEmbeddings --> embeddings_csvs;

    infectious_embeddings@{shape: bow-rect, label: "data/interim/fig6/id_infectious_embeddings_fig6.csv"};

    4b_fig6@{label: "4b_fig6.R"};
    embeddings_csvs --> 4b_fig6 --> infectious_embeddings;
    infectious_embeddings --> 4b_fig6 --> fig6[/Figure 10, S2/];
end
```

</details>
