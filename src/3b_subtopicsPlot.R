# this script has code for Fig 5 and 6

# code for Figure 5
rm(list = ls()); gc()
library(dplyr); library(ggplot2)
topicAssignments <- read.csv("../data/processed/assignment_corrected.csv")

whaTC <- read.csv("/Users/xtai/Library/CloudStorage/Box-Box/IndustryStandards/wha_topics_peritz/output/WHA69to76_topic_DONE3.csv") # row number should start from 10837
whaTC$row_number <- 10837:(10837 + nrow(whaTC) - 1)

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

pdf("../output/fig5_topics.pdf", width = 8, height = 5)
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



###############################################
## Fig 6
# run this code after generating embeddings in 4_robertaEmbeddings.ipynb 
# to get the subset of data needed for this figure, run the following. The data required for Fig 6 are saved in ___.
# embeddings <- read.csv("/Users/xtai/Library/CloudStorage/Box-Box/IndustryStandards/wha_topics_peritz/analysis/summaries/id_infectious_embeddings.csv")
# embeddings <- embeddings %>%
#   filter(row_number %in% topicAssignments$id) 
# 2874 rows 

rm(list = ls()); gc()
embeddings <- read.csv("/Users/xtai/Library/CloudStorage/Box-Box/IndustryStandards/wha_topics_peritz/analysis/summaries/id_infectious_embeddings_fig6.csv")

library(uwot)
set.seed(10)
umap_result <- uwot::umap(embeddings %>%
                            select(starts_with("embedding")), 
                          metric = "cosine", 
                          min_dist = .4,
                          n_neighbors = 50)
umap_data <- as.data.frame(umap_result)
names(umap_data) <- c("U1", "U2")
umap_data$row_number <- embeddings$row_number

viridis_colors <- viridis::viridis(n = 7, option = "B")[1:6]
custom_colors <- c(viridis_colors, "gray60")  # or any other color for "Other"


pdf("../output/fig6_umap.pdf", width = 8, height = 5)
topicAssignments %>%
  left_join(umap_data %>%
              select(row_number, starts_with("U")), by = c("id" = "row_number")) %>%
  mutate(topTopics = 
           factor(ifelse(output_topics %in% c("Access to Medicines",
                                              "Antimicrobial Resistance",
                                                 "Pandemic Preparedness",
                                                 "Polio Virus",
                                                 "Universal Access to Healthcare",
                                              "Tuberculosis"), output_topics, "Other"),
         levels = c("Access to Medicines",
                    "Antimicrobial Resistance",
                    "Pandemic Preparedness",
                    "Polio Virus",
                    "Universal Access to Healthcare",
                    "Tuberculosis",
                    "Other"))) %>%
  ggplot(aes(x = U1, y = U2, color = topTopics)) +
  geom_point(alpha = .8) +
  scale_color_manual(values = custom_colors) +
  # viridis::scale_color_viridis(discrete = TRUE, option = "A") +
  theme_minimal() +
  theme(
    # panel.grid = element_blank(),
    axis.ticks = element_blank()
  ) +
  labs(color = "",
       x = "UMAP1",
       y = "UMAP2")
dev.off()



