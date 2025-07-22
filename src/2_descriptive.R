# code for Fig 2
rm(list = ls()); gc()
library(dplyr)
library(stringr)

## BATCH 1 ------------------------------
# WHA 69 to 76 - topics from combination of human label (20%) and RoBERTa model

# d1 <- read.csv("./data/WHA69to76_topic_DONE3.csv")
df <- read.csv("/Users/xtai/Library/CloudStorage/Box-Box/IndustryStandards/wha_topics_peritz/output/WHA69to76_topic_DONE3.csv") # row number should start from 10837

df$year <- as.numeric(df$year)

######################
allCountries <- df %>%
  group_by(year) %>%
  summarize(percInf = mean(id_infectious),
            percMed = mean(id_medaccess),
            percUniv = mean(id_universal),
            percIP = mean(id_intellectual),
            percNut = mean(id_nutrition),
            percTob = mean(id_tobaccoalcohol),
            percNCD = mean(id_noncommunicable)
            )

# wide to long
allCountriesLong <- allCountries %>%
  tidyr::pivot_longer(cols = starts_with("perc"), 
                      names_to = "topic", 
                      names_prefix = "X", 
                      # names_transform = list(year = as.numeric),
                      values_to = "percentage")

viridis_colors <- viridis::viridis(n = 7, option = "B")#[1:6]
pdf("/Users/xtai/Desktop/industryStandards/weeklyPrep/6-10-25/6-12-25topicPercent.pdf", width = 7, height = 4)
allCountriesLong %>%
  mutate(topic = factor(topic, levels = c("percInf", "percNCD",
                                          "percMed", "percUniv", "percIP", "percNut", "percTob"), 
                        labels = c("Infectious Diseases", "Non-communicable Diseases",
                                   "Access to Medicine", "Universal Healthcare", "Intellectual Property", "Nutrition", "Tobacco and Alcohol"))) %>%
  ggplot(aes(x = year, 
             y = percentage, 
             col = topic)) +
  geom_line(linewidth = 1.3,) +
  theme_bw() +
  scale_color_manual(values = viridis_colors,
                     name = NULL
  ) +
  scale_y_continuous(labels = scales::percent) +
  scale_x_continuous(breaks = seq(2016, 2023, by = 1),
                     #expand = c(0, 0)
                     ) +
  labs(#title = myTitle,
       y = "Percent of statements",
       x = "")
dev.off()

