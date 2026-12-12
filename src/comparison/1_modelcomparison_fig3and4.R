## Figures 3 and 4
## Precision and Recall summary plots 
## Pulls directly from the "Performance" log in model_results_compare.xls


rm(list = ls()); gc()

library(tibble)
library(tidyverse)
library(readxl)
library(knitr)


# setwd("<set your path>")

perf <- read_excel("data/processed/model_results_compare.xlsx", sheet = "Performance") %>%
  mutate(n_test = as.numeric(n_test))

topic_labels <- c(
  infectious      = "Infectious Disease",
  noncommunicable = "Noncommunicable Dis.",
  medaccess       = "Access to Medicine",
  universal       = "Universal Healthcare",
  intellectual    = "Intellectual Property",
  nutrition       = "Nutrition",
  tobaccoalcohol  = "Tobacco & Alcohol"
)

# Short display names for known model IDs; anything not listed here falls
# back to the part of the HF path after the last "/", so brand-new models
# added to the log still get a readable (if unpolished) label automatically.
model_shortnames <- c(
  "meta-llama/Llama-3.2-3B-Instruct" = "Llama3B",
  "Qwen/Qwen3.6-27B"                 = "Qwen27B",
  "Qwen/Qwen3.6-35B-A3B"             = "Qwen35B",
  "google/gemma-4-31B-it"            = "Gemma31B",
  "google/gemma-4-26B-A4B-it"        = "Gemma26B"
)

# --- 1. Fixed baseline: BERT / RoBERTa 

baseline <- perf %>%
  filter(
    Model %in% c("bert_blurb_classifier", "FacebookAI/roberta-base")
  ) %>%
  group_by(Model, Category) %>%
  slice_max(Date, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  mutate(ModelLabel = recode(Model,
    "bert_blurb_classifier"    = "BERT",
    "FacebookAI/roberta-base"  = "RoBERTa"
  ))

# --- 2. Auto-discovered: every 0-shot/3-shot LLM chat run 

llm_runs <- perf %>%
  filter(
    str_detect(Strategy, "^[0-9]+-shot LLM Chat"),
    n_test == 1990
  ) %>%
  group_by(Model, Strategy, Category) %>%
  slice_max(Date, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  mutate(
    shot = str_extract(Strategy, "^[0-9]+-shot"),
    short_name = ifelse(
      Model %in% names(model_shortnames),
      model_shortnames[Model],
      sub(".*/", "", Model)
    ),
    ModelLabel = paste0(short_name, "-", shot)
  )

selected <- bind_rows(baseline, llm_runs)

# Order: pinned baselines first, then LLM runs in order of first appearance

llm_label_order <- llm_runs %>%
  distinct(ModelLabel, Model, Date) %>%
  arrange(Model, Date) %>%
  pull(ModelLabel) %>%
  unique()
model_order <- c("BERT", "RoBERTa", llm_label_order)

# Flag (without halting) any model missing one of the 7 topics

topic_counts <- table(selected$ModelLabel)
incomplete <- names(topic_counts)[topic_counts != length(topic_labels)]
if (length(incomplete) > 0) {
  missing_topics <- selected %>%
    filter(ModelLabel %in% incomplete) %>%
    group_by(ModelLabel) %>%
    summarise(missing = paste(setdiff(names(topic_labels), Category), collapse = ", "))
  warning("Incomplete topic coverage for: ",
          paste(sprintf("%s (missing: %s)", missing_topics$ModelLabel, missing_topics$missing),
                collapse = "; "))
}

# --- 3. Reshape to long format for plotting ---
df_long <- selected %>%
  transmute(
    Topic = topic_labels[Category],
    Model = factor(ModelLabel, levels = model_order),
    Precision = Precision,
    Recall = Recall
  ) %>%
  pivot_longer(cols = c(Precision, Recall), names_to = "Metric", values_to = "Value")

df_long$Metric <- factor(df_long$Metric, levels = c("Precision", "Recall"))
df_long$Topic <- factor(df_long$Topic, levels = topic_labels)

View(df_long)

# Shared plot builder so the three figures below stay visually consistent.
prec_recall_plot <- function(data) {
  ggplot(data, aes(x = Model, y = Value, fill = Metric)) +
    geom_col(position = position_dodge(width = 0.7), width = 0.65) +
    facet_wrap(~ Topic, ncol = 4) +
    labs(
      title = "",
      x = "Model",
      y = "Score (0-1)",
      fill = "Metric"
    ) +
    scale_y_continuous(limits = c(0, 1)) +
    theme_minimal(base_size = 11) +
    theme(
      axis.text.x = element_text(angle = 60, hjust = 1),
      panel.spacing = unit(1, "lines")
    )
}


# --- 4. Plot: BERT, RoBERTa, and 0-shot LLM runs only ---

zero_shot_models <- c("BERT", "RoBERTa", model_order[str_ends(model_order, "0-shot")])
df_zero_shot <- df_long %>%
  filter(Model %in% zero_shot_models) %>%
  mutate(Model = factor(Model, levels = zero_shot_models))

pdf("figure3.pdf", width = 9, height = 6)
print(prec_recall_plot(df_zero_shot))
dev.off()

# --- 5. Plot: 3-shot LLM runs only ---

three_shot_models <- model_order[str_ends(model_order, "3-shot")]
df_three_shot <- df_long %>%
  filter(Model %in% three_shot_models) %>%
  mutate(Model = factor(Model, levels = three_shot_models))

pdf("figure4.pdf", width = 9, height = 6)
print(prec_recall_plot(df_three_shot))
dev.off()

# --- 6. Table for Appendix ---

df_wide <- df_long %>%
  pivot_wider(
    names_from = Topic,
    values_from = Value
  )

kable(df_wide, format = "latex")

