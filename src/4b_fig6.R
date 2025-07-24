###############################################
## Fig 6
# run this code after generating embeddings in 4a_robertaEmbeddings.ipynb (id_infectious_embeddings.csv is the file that is needed)
# to get the subset of data needed for this figure, run the following. The data required for Fig 6 are saved in ___.
# embeddings <- read.csv("/Users/xtai/Library/CloudStorage/Box-Box/IndustryStandards/wha_topics_peritz/analysis/summaries/id_infectious_embeddings.csv") %>%
#   filter(year >= 2016)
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



