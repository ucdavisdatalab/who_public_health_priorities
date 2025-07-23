## INDUSTRY STANDARDS
## Author: Lauren Peritz
## Update: 2025 July 14
## Sequence: Run after executing 1_wha_roberta_finetune.py for every topic
## Purpose: Combine topic classification results from RoBERTa models
## NOTE: Gemini refined code to make more efficient but the result is less transparent


# Clear environment
rm(list = ls(all = TRUE))

# Load packages
library(dplyr)    
library(stringr)  
library(purrr)    # For functional programming (e.g., map, map_df)
library(readr)    

# Set directory 
setwd("/Users/lperitz/Documents/IndustryStandards/LP_git")

## FILE PATHS AND TOPICS --------------------------------------------
base_path <- "topic_model/data/intermediate/WHA69to76_roberta_classify_output_id_"
topics <- c("infectious", "medaccess", "universal", "intellectual",
            "nutrition", "tobaccoalcohol", "noncommunicable")

# Define the common columns for merge
common_cols <- c("num", "source", "id_num", "source_num", "year", "representative_from", "text")


## FUNCTION TO PARSE CLASSIFICATION RESULTS -------------------------------
parse_classification_string <- function(classification_string, topic_name) {
  label <- str_extract(classification_string, "(?<='label': ')[^']+(?=')")
  score <- as.numeric(str_extract(classification_string, "(?<='score': )\\d+\\.?\\d*"))
  binary_label <- as.integer(label == paste0("id_", topic_name))
  
  tibble(
    binary = binary_label,
    score = score
  )
}

## LOAD AND PROCESS DATA --------------------------------------------------

# Use purrr::map to read all CSVs and process them.
# For the first topic, we keep all common_cols.
# For subsequent topics, we only keep 'num' and the new binary/score cols for merging.

processed_dfs <- map(seq_along(topics), function(i) {
  topic <- topics[i]
  file_path <- paste0(base_path, topic, ".csv")
  df <- read_csv(file_path, show_col_types = FALSE)
  
  classification_col_name <- paste0("id_", topic)
  parsed_results <- parse_classification_string(df[[classification_col_name]], topic)
  
  # Create new columns with topic-specific prefixes
  df_processed <- df %>%
    mutate(
      !!paste0(substr(topic, 1, 3), "_b") := parsed_results$binary,
      !!paste0(substr(topic, 1, 3), "_score") := parsed_results$score
    )
  
  if (i == 1) {
    # For the first dataframe, select common_cols and its specific new columns
    df_processed %>%
      select(all_of(common_cols),
             !!paste0(substr(topic, 1, 3), "_b"),
             !!paste0(substr(topic, 1, 3), "_score"))
  } else {
    # For subsequent dataframes, only select 'num' and the new columns for merging
    df_processed %>%
      select(num,
             !!paste0(substr(topic, 1, 3), "_b"),
             !!paste0(substr(topic, 1, 3), "_score"))
  }
})

# First element of processed_dfs is base data frame with all common columns
d_base <- processed_dfs[[1]]

# Iterate through the remaining data frames and merge them
d_combined <- d_base
for (i in 2:length(processed_dfs)) {
  d_combined <- left_join(d_combined, processed_dfs[[i]], by = "num")
}

# Drop NAs
d_combined <- na.omit(d_combined)

# Tidy classification results and rename columns
d_class <- d_combined %>%
  mutate(id_manual = 0) %>%
  select(
    all_of(common_cols), id_manual,
    ends_with("_b"),
    ends_with("_score")
  )

old_b_names <- paste0(substr(topics, 1, 3), "_b")
new_b_names <- paste0("id_", topics)
names(d_class)[match(old_b_names, names(d_class))] <- new_b_names

## COMBINE WITH TRAINING DATA ---------------------------------------------
d_train <- read_csv("text_prep/data/gen/WHA69to76_topic_manual.csv", show_col_types = FALSE) %>%
  filter(id_manual == 1) %>%
  mutate(
    inf_score = NA_real_,
    med_score = NA_real_,
    uni_score = NA_real_,
    int_score = NA_real_,
    nut_score = NA_real_,
    tob_score = NA_real_,
    non_score = NA_real_
  ) %>%
  select(names(d_class))

if (!identical(names(d_class), names(d_train))) {
  warning("Column names of d_class and d_train do not match.")
}

d_all <- bind_rows(d_train, d_class) %>%
  arrange(num)

write_csv(d_all, "topic_model/data/gen/WHA69to76_roberta_topic_DONE_gemini.csv")
