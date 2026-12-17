## INDUSTRY STANDARDS
## Update: 2025 July 14
## Sequence: Run after executing 1_wha_roberta_finetune.py for every topic
## Purpose: Combine topic classification results from RoBERTa models


rm(list=ls(all=T))

# NOTE: Change directory to wherever this project is saved.
setwd("~/who_public_health_priorities/")


## LOAD CLASSIFICATION DATA ------------------------------
# These are the topic classification results from RoBERTa models

d_inf <- read.csv("data/interim/roberta/WHA69to76_roberta_classify_output_id_infectious.csv")
d_med <- read.csv("data/interim/roberta/WHA69to76_roberta_classify_output_id_medaccess.csv")
d_uni <- read.csv("data/interim/roberta/WHA69to76_roberta_classify_output_id_universal.csv")
d_int <- read.csv("data/interim/roberta/WHA69to76_roberta_classify_output_id_intellectual.csv")
d_nut <- read.csv("data/interim/roberta/WHA69to76_roberta_classify_output_id_nutrition.csv")
d_tob <- read.csv("data/interim/roberta/WHA69to76_roberta_classify_output_id_tobaccoalcohol.csv")
d_non <- read.csv("data/interim/roberta/WHA69to76_roberta_classify_output_id_noncommunicable.csv")

d_inf <- subset(d_inf, select = c("num","source","id_num","source_num","year","representative_from","text","id_infectious"))
d_med <- subset(d_med, select = c("num","id_medaccess"))
d_uni <- subset(d_uni, select = c("num","id_universal"))
d_int <- subset(d_int, select = c("num","id_intellectual"))
d_nut <- subset(d_nut, select = c("num","id_nutrition"))
d_tob <- subset(d_tob, select = c("num","id_tobaccoalcohol"))
d_non <- subset(d_non, select = c("num","id_noncommunicable"))

#### Parse results with regular expression ------------------------------------------
## obtain a binary class plus a score for probability the text is in the class

# id_infectious
inf <- gsub(".*'label': '(.*?)'.*", "\\1", d_inf$id_infectious)
d_inf$inf_b <- ifelse(inf=="id_infectious",1,0)
d_inf$inf_score <- as.numeric(gsub(".*'score': ([0-9.]+).*", "\\1", d_inf$id_infectious))

# id_medaccess
med <- gsub(".*'label': '(.*?)'.*", "\\1", d_med$id_medaccess)
d_med$med_b <- ifelse(med=="id_medaccess",1,0)
d_med$med_score <- as.numeric(gsub(".*'score': ([0-9.]+).*", "\\1", d_med$id_medaccess))

# id_universal
uni <- gsub(".*'label': '(.*?)'.*", "\\1", d_uni$id_universal)
d_uni$uni_b <- ifelse(uni=="id_universal",1,0)
d_uni$uni_score <- as.numeric(gsub(".*'score': ([0-9.]+).*", "\\1", d_uni$id_universal))

# id_intellectual
intel <- gsub(".*'label': '(.*?)'.*", "\\1", d_int$id_intellectual)
d_int$int_b <- ifelse(intel=="id_intellectual",1,0)
d_int$int_score <- as.numeric(gsub(".*'score': ([0-9.]+).*", "\\1", d_int$id_intellectual))

# # id_nutrition
nut <- gsub(".*'label': '(.*?)'.*", "\\1", d_nut$id_nutrition)
d_nut$nut_b <- ifelse(nut=="id_nutrition",1,0)
d_nut$nut_score <- as.numeric(gsub(".*'score': ([0-9.]+).*", "\\1", d_nut$id_nutrition))
 
# id_tobaccoalcohol
tob <- gsub(".*'label': '(.*?)'.*", "\\1", d_tob$id_tobaccoalcohol)
d_tob$tob_b <- ifelse(tob=="id_tobaccoalcohol",1,0)
d_tob$tob_score <- as.numeric(gsub(".*'score': ([0-9.]+).*", "\\1", d_tob$id_tobaccoalcohol))
 
# id_noncommunicable
non <- gsub(".*'label': '(.*?)'.*", "\\1", d_non$id_noncommunicable)
d_non$non_b <- ifelse(non=="id_tobaccoalcohol",1,0)
d_non$non_score <- as.numeric(gsub(".*'score': ([0-9.]+).*", "\\1", d_non$id_noncommunicable))


#### COMBINE ALL PREDICTIONS ------------------------------------------
## Assemble all the categories into a single dataset
d <- d_inf
d <- merge(d, d_med, "num")
d <- merge(d, d_uni, "num")
d <- merge(d, d_int, "num")
d <- merge(d, d_nut, "num")
d <- merge(d, d_tob, "num")
d <- merge(d, d_non, "num")

# drop NAs
d <- na.omit(d)

# Tidy classification results
d$id_manual <- 0

d_class <- subset(d, select = c("num","source","id_num","source_num","year","representative_from","text","id_manual",
                                "inf_b","med_b","uni_b","int_b", "nut_b", "tob_b", "non_b",
                                "inf_score","med_score","uni_score", "int_score", "nut_score", "tob_score", "non_score"))

colnames(d_class)[9:15]<-c("id_infectious","id_medaccess","id_universal","id_intellectual", "id_nutrition", "id_tobaccoalcohol", "id_noncommunicable")


#### COMBINE WITH TRAINING DATA ----------------------------------------
# Human labeled sample used to fine-tune RoBERTa models

d_train <- read.csv("data/processed/WHA69to76_topic_manual.csv")
d_train <- subset(d_train, id_manual==1, select = c("num","source","id_num","source_num","year",
                                          "representative_from","text","id_manual",
                                          "id_infectious","id_medaccess","id_universal",
                                          "id_intellectual","id_nutrition",
                                          "id_tobaccoalcohol", "id_noncommunicable"))

d_train$inf_score <- NA
d_train$med_score <- NA
d_train$uni_score <- NA
d_train$int_score <- NA
d_train$nut_score <- NA
d_train$tob_score <- NA
d_train$non_score <- NA

# Check columns match
names(d_class)==names(d_train)

# combine training (hand labeled) and modeled (predicted) data 
d_all <- rbind(d_train,d_class)
d_all <- d_all[order(d_all$num),]

View(d_all)

# Save
write.csv(d_all, "data/processed/bert_roberta/WHA69to76_roberta_topic_DONE.csv", row.names = F)

# tidy up
rm(d, d_class, d_train, d_inf, d_int, d_med, d_uni, d_non, d_nut, d_tob, inf, intel, med, uni, non, nut, tob)



