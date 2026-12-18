# this script has code for Fig 8

# code for Figure 8
rm(list = ls()); gc()
library(dplyr)
library(ggplot2)

topicAssignments <- read.csv("data/processed/topicgpt/assignment_corrected.csv")

whaTC <- read.csv("data/processed/bert_roberta/WHA69to76_roberta_topic_DONE.csv") 
whaTC$row_number <- 10837:(10837 + nrow(whaTC) - 1) # old file had row numbers start from 10837

topicAssignments <- topicAssignments %>%
  left_join(whaTC %>%
              select(year, row_number), by = c("id" = "row_number"))

# any(is.na(topicAssignments$year)) # FALSE --- correct

allowedTopics <- c("Water, Sanitation and Hygiene (WASH)", "Intellectual Property", "Tuberculosis", "Pox Viruses", "Laboratory Biosafety", "Pandemic Preparedness", "Budget Management", "Vaccine Hesitancy and Vaccine Equity", "Polio Virus", "Universal Access to Healthcare", "Access to Medicines", "Conflict and Refugee Health", "Climate and Environment", "Antimicrobial Resistance", "HIV/AIDS", "Vector-Borne Diseases", "Neglected Tropical Diseases", "Women's, Children's and Adolescents' Health", "Health Systems", "None")

length(unique(topicAssignments$output_topics)) # 78
sum(topicAssignments$output_topics %in% allowedTopics) # 2755 out of 2874

yearCounts <- topicAssignments %>%
  group_by(year) %>%
  summarize(numYear = n())

topicYear <- topicAssignments %>%
  mutate(output_topics = ifelse(output_topics %in% allowedTopics, output_topics, "None")) %>%
  # filter(output_topics %in% allowedTopics[-18]) %>%
  group_by(year, output_topics) %>%
  summarize(numStatements = n()) %>%
  left_join(yearCounts) %>%
  mutate(prop = numStatements/numYear)

pdf("figures/fig8_topics.pdf", width = 8, height = 5)
forPlot <- topicYear %>%
  ungroup() %>%
  tidyr::complete(year, output_topics, fill = list(prop = 0)) %>%
  mutate(
    output_topics = factor(output_topics, levels = {
      lvls <- setdiff(unique(output_topics), "None")
      c(sort(lvls), "None")  # Alphabetical order, but "None" last
    })
  ) %>%
  mutate(text_color = ifelse(prop * 100 > 35, "black", "white"))
forPlot %>%
  ggplot(aes(x = year, y = output_topics, fill = prop*100)) +
  theme_minimal() +
  theme(
    # panel.grid = element_blank(),
    axis.ticks = element_blank()
  ) +
  geom_tile() +
  geom_text(aes(label = sprintf("%2.1f", prop*100), color = text_color), size = 4) +
  scale_color_identity() +
  scale_y_discrete(limits = rev(levels(forPlot$output_topics))) +
  scale_x_continuous(breaks = seq(min(topicYear$year), max(topicYear$year), by = 1),
                     expand = c(0, 0)) +
  viridis::scale_fill_viridis(option = "A", direction = 1, labels = scales::label_percent(scale = 1)) +
  labs(fill = "",
       x = "",
       y = "")# +
  # scale_fill_continuous(labels = scales::label_percent(scale = 1))
dev.off()


