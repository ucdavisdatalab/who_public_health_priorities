## Table S1
## Topic distribution in the human-labeled training data (supplementary material)
## Sequence: Run after 3_wha_combine_clean.R, which writes data/processed/WHA69to76_topic_manual.csv

rm(list = ls()); gc()

library(tidyverse)
library(knitr)


# NOTE: Change directory to wherever this project is saved.
setwd("~/who_public_health_priorities/")

# --- 1. Load the human-labeled training passages (id_manual == 1; n = 1736)

training <- read.csv("data/processed/WHA69to76_topic_manual.csv") %>%
  filter(id_manual == 1)

# Topic rows, in the order shown in Table S1
topic_labels <- c(
  id_infectious      = "Infectious Disease",
  id_medaccess       = "Access to Medicine",
  id_universal       = "Universal Healthcare",
  id_intellectual    = "Intellectual Property",
  id_nutrition       = "Nutrition",
  id_tobaccoalcohol  = "Tobacco & Alcohol",
  id_noncommunicable = "Noncommunicable Disease"
)

# One passage (A74_473) has a missing id_noncommunicable label; it is counted as negative (0)
training <- training %>%
  mutate(across(all_of(names(topic_labels)), ~ replace_na(.x, 0)))

# --- 2. Table S1: negative count, positive count and positive proportion by topic

tableS1 <- training %>%
  select(all_of(names(topic_labels))) %>%
  pivot_longer(everything(), names_to = "topic", values_to = "label") %>%
  group_by(topic) %>%
  summarise(
    n_neg = sum(label == 0),
    n_pos = sum(label == 1),
    proportion_pos = n_pos / n()
  ) %>%
  mutate(Topic = factor(topic_labels[topic], levels = topic_labels)) %>%
  arrange(Topic) %>%
  select(Topic, n_neg, n_pos, proportion_pos)

print(tableS1, width = Inf)

# LaTeX version for the supplementary material
tableS1_tex <- tableS1 %>%
  mutate(Topic = gsub("&", "\\\\&", Topic)) %>%
  kable(format = "latex", digits = 3, booktabs = TRUE,
                     col.names = c("Topic", "$n_-$", "$n_+$", "Proportion $+$"),
                     escape = FALSE,
                     caption = "Topic Distribution Labeled Training Data")
print(tableS1_tex)
writeLines(tableS1_tex, "figures/tableS1.tex")
