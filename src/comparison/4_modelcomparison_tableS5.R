## Table S5
## Precision and recall for topic classification task, by model (rows) and topic (columns)
## Uses the same runs as Table 1 (2_modelcomparison_table1.R), from the "Performance" log
## in model_results_compare.xlsx. Topic columns follow the Table 1 order.


rm(list = ls()); gc()

library(tidyverse)
library(readxl)
library(knitr)


# NOTE: Change directory to wherever this project is saved.
setwd("~/who_public_health_priorities/")

perf <- read_excel("data/processed/model_results_compare.xlsx", sheet = "Performance") %>%
  mutate(n_test = as.numeric(n_test))

# Topic columns, in the order shown in Table 1 and Table S5
topic_labels <- c(
  infectious      = "Infectious Disease",
  noncommunicable = "Noncommunicable",
  medaccess       = "Access to Medicine",
  universal       = "Universal Healthcare",
  intellectual    = "Intellectual Property",
  nutrition       = "Nutrition",
  tobaccoalcohol  = "Tobacco & Alcohol"
)

# Display names for model IDs
model_names <- c(
  "bert_blurb_classifier"            = "BERT",
  "FacebookAI/roberta-base"          = "RoBERTa",
  "meta-llama/Llama-3.2-3B-Instruct" = "Llama 3.2-3B",
  "Qwen/Qwen3.6-27B"                 = "Qwen 3.6-27B",
  "Qwen/Qwen3.6-35B-A3B"             = "Qwen 3.6-35B",
  "google/gemma-4-31B-it"            = "Gemma 4-31B",
  "google/gemma-4-26B-A4B-it"        = "Gemma 4-26B"
)

# Model rows, in the order shown in Table 1 and Table S5
model_order <- c(
  "BERT",
  "RoBERTa",
  "Qwen 3.6-35B 0-shot",
  "Gemma 4-26B 0-shot",
  "Llama 3.2-3B 0-shot",
  "Qwen 3.6-35B 3-shot",
  "Gemma 4-26B 3-shot",
  "Llama 3.2-3B 3-shot",
  "Qwen 3.6-27B 3-shot",
  "Gemma 4-31B 3-shot"
)

# --- 1. BERT / RoBERTa: most recent run for each topic

baseline <- perf %>%
  filter(Model %in% c("bert_blurb_classifier", "FacebookAI/roberta-base")) %>%
  group_by(Model, Category) %>%
  slice_max(Date, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  mutate(ModelLabel = model_names[Model])

# --- 2. LLMs: most recent 0-shot and 3-shot run for each topic

llm_runs <- perf %>%
  filter(
    str_detect(Strategy, "^[0-9]+-shot LLM Chat"),
    n_test == 1990
  ) %>%
  group_by(Model, Strategy, Category) %>%
  slice_max(Date, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  mutate(ModelLabel = paste(model_names[Model], str_extract(Strategy, "^[0-9]+-shot")))

selected <- bind_rows(baseline, llm_runs)

# Flag (without halting) any expected model that is missing a topic
missing <- expand_grid(ModelLabel = model_order, Category = names(topic_labels)) %>%
  anti_join(selected, by = c("ModelLabel", "Category"))
if (nrow(missing) > 0) {
  warning("Missing results for: ",
          paste(sprintf("%s/%s", missing$ModelLabel, missing$Category), collapse = "; "))
}

# --- 3. Table S5: precision and recall, models in rows and topics in columns

tableS5 <- selected %>%
  filter(ModelLabel %in% model_order) %>%
  transmute(
    Model = factor(ModelLabel, levels = model_order),
    Topic = factor(topic_labels[Category], levels = topic_labels),
    Precision, Recall
  ) %>%
  pivot_longer(c(Precision, Recall), names_to = "Statistic", values_to = "value") %>%
  arrange(Topic) %>%
  pivot_wider(names_from = Topic, values_from = value) %>%
  arrange(Model, Statistic)

print(tableS5, width = Inf, n = Inf)

# LaTeX version for the supplementary material (model name on the Precision row only)
tableS5_tex <- tableS5 %>%
  mutate(Model = if_else(Statistic == "Precision", as.character(Model), "")) %>%
  kable(format = "latex", digits = 2, booktabs = TRUE, escape = FALSE,
        col.names = gsub("&", "\\\\&", names(.)),
        linesep = c("", "\\addlinespace"),  # small gap after each model's two rows
        caption = "Precision and Recall for Topic Classification Task")
print(tableS5_tex)
writeLines(tableS5_tex, "figures/tableS5.tex")
