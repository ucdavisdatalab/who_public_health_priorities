###############################################
## Fig 10 (previously fig 6)
# run this code after generating embeddings in 4a_robertaEmbeddings.ipynb (id_infectious_embeddings.csv is the file that is needed)
# to get the subset of data needed for this figure, run the following. The data required for Fig 10 are saved in data/interim/fig6/id_infectious_embeddings_fig6.csv.
#
# embeddings <- read.csv("data/interim/fig6/id_infectious_embeddings.csv") %>%
#   filter(year >= 2016)
#
# 2874 rows

rm(list = ls()); gc()
library(uwot)
library(dplyr); library(ggplot2)

topicAssignments <- read.csv("data/processed/topicgpt/assignment_corrected.csv")

set.seed(10)

embeddings <- read.csv("data/interim/fig6/id_infectious_embeddings_fig6.csv")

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


pdf("figures/fig6_umap.pdf", width = 8, height = 5)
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



################ FIG S2: PCA ###################
tmp <- embeddings %>%
  select(starts_with("embedding"))
pca_result <- prcomp(tmp, center = TRUE, scale = TRUE)

forPlot <- pca_result$x[, 1:2]

pca_data <- as.data.frame(pca_result$x[, 1:2])
pca_data$row_number <- embeddings$row_number


pdf("figures/wha_infectious_pca.pdf", width = 6, height = 6)
topicAssignments %>%
  left_join(pca_data %>%
              select(row_number, starts_with("PC")), by = c("id" = "row_number")) %>%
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
                             "Other")
           )) %>%
  ggplot(aes(x = PC1, y = PC2, color = topTopics)) +
  geom_point(alpha = .8) +
  scale_color_manual(values = custom_colors,
                     labels = c("Access to Medicines" = "Access to\nMedicine",
                                "Universal Access to Healthcare" = "Universal Access\nto Healthcare",
                                "Pandemic Preparedness" = "Pandemic\nPreparedness",
                                "Antimicrobial Resistance" = "Antimicrobial\nResistance")) +
  # viridis::scale_color_viridis(discrete = TRUE, option = "A") +
  theme_minimal() +
  theme(
    # panel.grid = element_blank(),
    axis.ticks = element_blank(),
    legend.position = "bottom",
    text = element_text(size = 14)
  ) +
  labs(color = "",
       x = "PC1",
       y = "PC2")
dev.off()
