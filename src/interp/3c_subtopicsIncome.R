## Figure 9
## Infectious disease subtopic prevalence by country income group
## Run after 3a_subtopics_generate.ipynb (subtopic assignments) and the
## RoBERTa classifier pipeline (WHA69to76_roberta_topic_DONE.csv)
##
## Inputs:
##   data/processed/topicgpt/assignment_corrected.csv           subtopic per statement
##   data/processed/bert_roberta/WHA69to76_roberta_topic_DONE.csv  WHA statements
##   data/raw/wb_countries.xlsx                                 World Bank income groups
## Output:
##   figures/fig9_subtopics_income.pdf


rm(list = ls()); gc()

library(dplyr)
library(ggplot2)
library(readxl)
library(stringr)

# NOTE: Change directory to wherever this project is saved.
setwd("~/who_public_health_priorities/")


#### 1. LOAD DATA ---------------------------------------------------------------

topicAssignments <- read.csv("data/processed/topicgpt/assignment_corrected.csv")

whaTC <- read.csv("data/processed/bert_roberta/WHA69to76_roberta_topic_DONE.csv")
# Subtopic assignment IDs use row numbers that start from 10837 (as in 3b_subtopicsPlot.R)
whaTC$row_number <- 10837:(10837 + nrow(whaTC) - 1)

wb <- read_excel("data/raw/wb_countries.xlsx") %>%
  select(CountryName, Code, Region, IncomeGroup)


#### 2. MATCH SPEAKERS TO WORLD BANK INCOME GROUPS ------------------------------

# Standardize speaker names, then match to country names
cleaned_names <- whaTC$representative_from %>%
  str_to_lower() %>%
  str_replace_all("_", " ") %>%
  str_replace_all("\\s+", " ") %>%
  str_trim() %>%
  str_to_title()

whaTC$matched_country <- countrycode::countryname(cleaned_names, warn = TRUE)

# Align matched names with World Bank country names
whaTC <- whaTC %>%
  mutate(matched_country = case_when(
    matched_country %in% c("Congo - Brazzaville", "Congo - Kinshasa") ~ "Congo",
    matched_country == "Micronesia (Federated States of)" ~ "Micronesia",
    matched_country == "Myanmar (Burma)" ~ "Myanmar",
    TRUE ~ matched_country
  ))

# Short income group labels
wb <- wb %>%
  mutate(IncomeGroup = case_when(
    IncomeGroup == "Low income"          ~ "Low",
    IncomeGroup == "Lower middle income" ~ "Lower-middle",
    IncomeGroup == "Upper middle income" ~ "Upper-middle",
    IncomeGroup == "High income"         ~ "High",
    TRUE ~ NA_character_
  ))

# Speakers not matched to a World Bank country are non-state participants
whaTC <- whaTC %>%
  left_join(wb, by = c("matched_country" = "CountryName")) %>%
  mutate(IncomeGroup = ifelse(is.na(IncomeGroup), "Non-state", IncomeGroup))


#### 3. MERGE INCOME GROUPS WITH SUBTOPIC ASSIGNMENTS ---------------------------

topicAssignments <- topicAssignments %>%
  left_join(whaTC %>% select(row_number, year, IncomeGroup),
            by = c("id" = "row_number"))

# Subtopics shown in the figure; any other assigned label is counted as "None"
allowedTopics <- c("Water, Sanitation and Hygiene (WASH)", "Intellectual Property",
                   "Tuberculosis", "Pox Viruses", "Laboratory Biosafety",
                   "Pandemic Preparedness", "Budget Management",
                   "Vaccine Hesitancy and Vaccine Equity", "Polio Virus",
                   "Universal Access to Healthcare", "Access to Medicines",
                   "Conflict and Refugee Health", "Climate and Environment",
                   "Antimicrobial Resistance", "HIV/AIDS", "Vector-Borne Diseases",
                   "Neglected Tropical Diseases",
                   "Women's, Children's and Adolescents' Health", "Health Systems",
                   "None")

topicAssignments <- topicAssignments %>%
  mutate(output_topics = ifelse(output_topics %in% allowedTopics, output_topics, "None"))


#### 4. SUBTOPIC SHARE OF STATEMENTS BY INCOME GROUP ----------------------------

incomeCounts <- topicAssignments %>%
  count(IncomeGroup, name = "numIncome")

topicIncome <- topicAssignments %>%
  count(IncomeGroup, output_topics, name = "numStatements") %>%
  left_join(incomeCounts, by = "IncomeGroup") %>%
  mutate(prop = numStatements / numIncome)


#### 5. FIGURE 9 ----------------------------------------------------------------

forPlot <- topicIncome %>%
  tidyr::complete(IncomeGroup, output_topics, fill = list(prop = 0)) %>%
  mutate(
    # Alphabetical order, with "None" last
    output_topics = factor(output_topics,
                           levels = c(sort(setdiff(unique(output_topics), "None")), "None")),
    IncomeGroup = factor(IncomeGroup,
                         levels = c("Low", "Lower-middle", "Upper-middle", "High", "Non-state")),
    text_color = ifelse(prop * 100 > 23, "black", "white")
  )

fig9 <- ggplot(forPlot, aes(x = IncomeGroup, y = output_topics, fill = prop * 100)) +
  geom_tile() +
  geom_text(aes(label = sprintf("%2.1f", prop * 100), color = text_color), size = 4) +
  scale_color_identity() +
  scale_y_discrete(limits = rev(levels(forPlot$output_topics))) +
  viridis::scale_fill_viridis(option = "A", direction = 1,
                              labels = scales::label_percent(scale = 1)) +
  labs(fill = "", x = "", y = "") +
  theme_minimal() +
  theme(axis.ticks = element_blank())

pdf("figures/fig9_subtopics_income.pdf", width = 8, height = 6)
print(fig9)
dev.off()
