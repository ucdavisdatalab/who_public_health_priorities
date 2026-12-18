## Table S2
## Linguistic diversity of the positive-class training passages, by topic (supplementary material)
## Sequence: Run after 3_wha_combine_clean.R, which writes data/processed/WHA69to76_topic_manual.csv
##   Scope       = unique words in topic / unique words in training set
##   Homogeneity = unique words in topic / total words in topic
## Words are lowercased, split on word boundaries, and common stop words are removed.

rm(list = ls()); gc()

library(tidyverse)
library(knitr)


# NOTE: Change directory to wherever this project is saved.
setwd("~/who_public_health_priorities/")

# --- 1. Load the human-labeled training passages (id_manual == 1; n = 1736)

training <- read.csv("data/processed/WHA69to76_topic_manual.csv") %>%
  filter(id_manual == 1)

# Topic rows, in the order shown in Table S2
topic_labels <- c(
  id_infectious      = "Infectious Disease",
  id_medaccess       = "Access to Medicine",
  id_universal       = "Universal Healthcare",
  id_intellectual    = "Intellectual Property",
  id_nutrition       = "Nutrition",
  id_tobaccoalcohol  = "Tobacco & Alcohol",
  id_noncommunicable = "Noncommunicable Disease"
)

# Common stop words removed before counting
stop_words <- c(
  "the", "and", "a", "to", "of", "in", "is", "it", "that", "on", "for", "with", "as", "was", "be",
  "by", "has", "have", "had", "do", "does", "did", "are", "were", "at", "from", "but", "not", "this",
  "will", "would", "can", "could", "should", "may", "might", "must", "or", "so", "if", "then",
  "than", "an", "he", "she", "they", "we", "you", "me", "him", "her", "us", "them", "my", "your",
  "his", "its", "our", "their", "mine", "yours", "hers", "ours", "theirs", "what", "which", "who",
  "whom", "whose", "where", "when", "why", "how", "all", "any", "both", "each", "few", "more",
  "most", "other", "some", "such", "no", "nor", "only", "own", "same", "too", "very", "s", "t",
  "just", "don", "now"
)

# --- 2. Tokenize: one row per word occurrence, stop words removed

words <- training %>%
  select(source_num, text, all_of(names(topic_labels))) %>%
  mutate(word = str_extract_all(str_to_lower(text), "\\b\\w+\\b")) %>%
  select(-text) %>%
  unnest(word) %>%
  filter(!word %in% stop_words)

n_unique_training <- n_distinct(words$word)  # 7785

# --- 3. Table S2: unique words, scope and homogeneity for each topic's positive passages

tableS2 <- words %>%
  pivot_longer(all_of(names(topic_labels)), names_to = "topic", values_to = "label") %>%
  filter(label == 1) %>%
  group_by(topic) %>%
  summarise(
    unique_words = n_distinct(word),
    scope = unique_words / n_unique_training,
    homogeneity = unique_words / n()
  ) %>%
  mutate(Topic = factor(topic_labels[topic], levels = topic_labels)) %>%
  arrange(Topic) %>%
  select(Topic, unique_words, scope, homogeneity)

cat("Unique words in training set:", n_unique_training, "\n")
print(tableS2, width = Inf)

# LaTeX version for the supplementary material
tableS2_tex <- tableS2 %>%
  mutate(Topic = gsub("&", "\\\\&", Topic)) %>%
  kable(format = "latex", digits = 3, booktabs = TRUE, escape = FALSE,
        col.names = c("Topic", "Unique Words", "Topic Scope", "Homogeneity"),
        caption = "Linguistic Diversity in Training Data By Topic, Positive Classification")
print(tableS2_tex)
writeLines(tableS2_tex, "figures/tableS2.tex")
