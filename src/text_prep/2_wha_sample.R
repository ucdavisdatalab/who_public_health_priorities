## INDUSTRY STANDARDS
## Author: Lauren Peritz
## Update: 2025 July 14
## Sequence: Run after executing 1_wha_extract.py
## Purpose: Prepare sample of WHA meeting minutes for hand labeling

# NOTE: Change directory to wherever this project is saved.
setwd("~/who_public_health_priorities/")

set.seed(1234)
library(tidyverse)


#### WHA meeting minutes dataframe cleanup function -------------------------------
cleanup_wha <- function(filename){
  d <- read.csv(paste("data/interim/text_prep/", filename, sep = ""), header = TRUE,fileEncoding = "UTF-8")[,1:7]
  f <- substr(as.character(filename), 1, 3)

  # trim file
  d$id_num <- as.numeric(d$id_num)
  d <- d[is.na(d$id_num)==FALSE,]
  d <- d[d$representative_from != "",]

  # convert non ascii characters
  d$raw_text <- textclean::replace_non_ascii(d$raw_text)
  d$text <- textclean::replace_non_ascii(d$text)

  # stratified random sample for manual labeling
  m <- sample(x=c(0,1), size = nrow(d), replace = TRUE, prob=c(0.8, 0.2)) 
  d$id_manual <- m
  d$id_infectious <- ""
  d$id_medaccess <- ""
  d$id_universal <- ""
  d$id_intellectual <- ""
  d$id_nutrition <- ""
  d$id_tobaccoalcohol <-""
  d$id_noncommunicable <-""

  # write to file
  write.csv(d, paste("data/interim/text_prep/",f,"_topic_manual.csv", sep = ""),
            row.names = FALSE, fileEncoding = "UTF-8")

  return(filename)
}


# RUN FOR EACH WHA MEETING - commented out to not overwrite hand labeled data.

#cleanup_wha("A69.csv")
#cleanup_wha("A70.csv")
#cleanup_wha("A71.csv")
#cleanup_wha("A72.csv")
#cleanup_wha("A73.csv")
#cleanup_wha("A74.csv")
#cleanup_wha("A75.csv")
#cleanup_wha("A76.csv")

#### RESEARCHER LABELING TASK -----------------------------

# Researcher goes to directory "text_prep/src_files" to locate csv files with sampled text.
# Researcher labels the topics of text excerpts where "id_manual = 1" for desired topics.
# The researcher saves this work for subsequent analysis.

