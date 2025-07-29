## INDUSTRY STANDARDS
## Author: Lauren Peritz
## Update: 2025 July 14
## Sequence: Run after executing:
                    # 1_wha_extract.py,
                    # 2_wha_sample.R, and
                    # performing human-labeling of training sample
## Purpose: clean up and combine data for LLM

# NOTE: Change directory to wherever this project is saved.
setwd("~/who_public_health_priorities/")

set.seed(1234)
library(tidyverse)


#### 3. CLEAN UP HUMAN-LABELED DATA AND COMBINE FOR LLM --------------

# load wha meeting minutes
A69 <- read.csv("data/interim/text_prep/A69_topic_manual.csv")
A70 <- read.csv("data/interim/text_prep/A70_topic_manual.csv")
A71 <- read.csv("data/interim/text_prep/A71_topic_manual.csv")
A72 <- read.csv("data/interim/text_prep/A72_topic_manual.csv")
A73 <- read.csv("data/interim/text_prep/A73_topic_manual.csv")
A74 <- read.csv("data/interim/text_prep/A74_topic_manual.csv")
A75 <- read.csv("data/interim/text_prep/A75_topic_manual.csv")
A76 <- read.csv("data/interim/text_prep/A76_topic_manual.csv")

# Add meeting years
A69$year = 2016
A70$year = 2017
A71$year = 2018
A72$year = 2019
A73$year = 2020
A74$year = 2021
A75$year = 2022
A76$year = 2023


# Combine
d <- rbind(A69, A70, A71, A72, A73, A74, A75, A76)
d$num <- 1:nrow(d) # text chunk ID
d$source_num <- paste(d$source,d$id_num, sep="_")

d <- subset(d, select = c("num", "source", "id_num", "source_num", "year", "representative_from", "text",
                           "id_manual", "id_infectious", "id_medaccess", "id_universal",
                           "id_intellectual", "id_nutrition", "id_tobaccoalcohol", "id_noncommunicable"))

## tidy up idiosyncracies in data

# Remove trailing white space
d$representative_from <- sub("\\s+$", "", d$representative_from)

# Consolidate similar names, typos (specific to WHA data)
d$representative_from <- ifelse((d$representative_from =="DECINS SANS FRONTIERES INTERNATIONALERES INTERNATIONAL"), "DECINS SANS FRONTIERES INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="DEMOCRATIC PEOPLE'S REPUBLIC OF KOREA"), "DEMOCRATIC PEOPLES REPUBLIC OF KOREA", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="GLOBAL HEALTH COUNCIL INC"|d$representative_from=="GLOBAL HEALTH COUNCIL INC."|d$representative_from=="GLOBAL HEALTH COUNCIL, INC."), "GLOBAL HEALTH COUNCIL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="PHILLIPPINES"), "PHILIPPINES", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="TURKIYE"), "TURKEY", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="United States of America"|d$representative_from=="THE UNITED STATES OF AMERICA"), "UNITED STATES OF AMERICA", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="UNITED KINGOM OF GREAT BRITAIN AND NORTHERN "|d$representative_from =="UNITED KINGDOM OF GREAT BRITAIN AND"|d$representative_from=="UNITED KINGDOM OF GREAT BRITAIN AND NORTHERN"|d$representative_from=="UNITED KINGDOM OF GREAT BRITAIN AND NORTHERN IRELAND"|d$representative_from=="UNITED KINGOM OF GREAT BRITAIN AND NORTHERN"|d$representative_from=="UNITED KINGDOM"), "UNITED KINGDOM OF GREAT BRITAIN", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="WATER AID INTERNATIONAL"|d$representative_from =="WATERAID"), "WATERAID INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="INTRAHEALTH INTERNATIONAL INC"), "INTRAHEALTH INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="MEDICINES PATENT POOL FOUNDATION"), "MEDICINES PATENT POOL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="KIRABITI"), "KIRABATI", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="COTE D"), "COTE D'IVOIRE", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="WOMEN DELIVER, INC."), "WOMEN DELIVER", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="WOMEN IN GLOBAL HEALTH, INC."), "WOMEN IN GLOBAL HEALTH, INC", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="WORLD MEDICAL ASSOCIATION INC"|d$representative_from =="WORLD MEDICAL ASSOCIATION INC."|d$representative_from =="WORLD MEDICAL ASSOCIATION, INC"|d$representative_from =="WORLD MEDICAL ASSOCIATION, INC."|d$representative_from=="THE WORLD MEDICAL ASSOCIATION INC."|d$representative_from=="THE WORLD MEDICAL ASSOCIATION, INC."), "WORLD MEDICAL ASSOCIATION", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="THE RUSSIAN FEDERATION"), "RUSSIAN FEDERATION", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="VIET NAM"), "VIETNAM", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="WORLD CONFEREDERATION FOR PHYSICAL THERAPY"), "WORLD CONFEDERATION FOR PHYSICAL THERAPY", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="WORLD VISION INTERNATIONAL ASSOCIATIONS"), "WORLD VISION INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="THE ROYAL COMMONWEALTH SOCIETY FOR THE"|d$representative_from=="THE ROYAL COMMONWEALTH SOCIETY FOR THE BLIND - SIGHTSAVERS"|d$representative_from=="THE ROYAL COMMONWEALTH SOCIETY FOR THE BLIND (SIGHTSAVERS)"), "THE ROYAL COMMONWEALTH SOCIETY FOR THE BLIND", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="MEDICUS MUNDI INTERNATIONAL - INTERNATIONAL ORGANISATION FOR COOPERATION IN HEALTH CARE"|d$representative_from== "MEDICUS MUNDI INTERNATIONAL - INTERNATIONAL ORGANIZATION FOR COOPERATION IN HEALTH CARE"|d$representative_from=="MEDICUS MUNDI INTERNATIONAL - NETWORK   FOR ALL, - NETWORK   FOR ALL"|d$representative_from== "MEDICUS MUNDI INTERNATIONAL - NETWORK FOR ALL,"|d$representative_from=="MEDICUS MUNDI INTERNATIONAL - NETWORK HEALTH FOR ALL"|d$representative_from=="MEDICUS MUNDI INTERNATIONAL - NETWORK HEALTH FOR ALL,"|d$representative_from=="MEDICUS MUNDI INTERNATIONAL -- INTERNATIONAL ORGANISATION FOR COOPERATION IN HEALTH CARE"|d$representative_from=="MEDICUS MUNDI INTERNATIONAL, INC.- INTERNATIONAL ORGANISATION FOR COOPERATION IN HEALTH CARE"), "MEDICUS MUNDI INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="ALZHEIMER"|d$representative_from=="ALZHEIMER's DISEASE INTERNATIONAL"), "ALZHEIMER'S DISEASE INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="SECRETARIAT of the WHO FRAMEWORK CONVENTION ON TOBACCO CONTROL"), "SECRETARIAT OF THE WHO FRAMEWORK CONVENTION ON TOBACCO CONTROL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="KIRABATI"), "KIRIBATI", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="LAO PEOPLE"),"LAO PEOPLE'S DEMOCRATIC REPUBLIC", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="THE INTERNATIONAL SOCIETY FOR QUALITY IN HEALTH"),"THE INTERNATIONAL SOCIETY FOR QUALITY IN HEALTH CARE INCORPORATED", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="KINGDOM OF THE NETHERLANDS"), "NETHERLANDS", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="KNOWLEDGE ECOLOGY INTERNATIONAL INC."|d$representative_from=="KNOWLEDGE ECOLOGY INTERNATIONAL, INC."), "KNOWLEDGE ECOLOGY INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="INTRAHEALTH INTERNATIONAL INC."|d$representative_from=="INTRAHEALTH INTERNATIONAL, INC."|d$representative_from=="INTRAHEALTH INTERNATIONAL, INC.,"), "INTRAHEALTH INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="INTERNATIONAL FEDERATION OF MEDICAL STUDENTS ASSOCIATIONS"|d$representative_from=="INTERNATIONAL FEDERATION OF MEDICAL STUDENTS' ASSOCIATIONS"),"INTERNATIONAL FEDERATION OF MEDICAL STUDENTS", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="ACTION CONTRE LA FAIM INTERNATIONAL"), "ACTION AGAINST HUNGER INTERNATIONAL", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="HANDICAP INTERNATIONAL"), "HANDICAP INTERNATIONAL FEDERATION", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="INTERNATIONAL ASSOCIATION FOR HOSPICE AND PALLIATIVE CARE, INC."|d$representative_from=="INTERNATIONAL ASSOCIATION FOR HOSPICE AND PALLIEATIVE CARE INC."), "INTERNATIONAL ASSOCIATION FOR HOSPICE AND PALLIATIVE CARE INC.", d$representative_from)
d$representative_from <- ifelse((d$representative_from =="CARITAS INTERNATIONAL"), "CARITAS INTERNATIONALIS" , d$representative_from)



# check
sort(unique(d$representative_from))
head(d)


## save full file
write.csv(d, "data/processed/WHA69to76_topic_manual.csv", row.names = F, na="")

