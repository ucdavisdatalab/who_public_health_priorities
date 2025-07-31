### this script downloads interpretability results from google drive and prints lists for Fig 4
# alternatively, intermediate data sets have been saved in ../data/processed/IG_summary_XXX.csv,
# where XXX is the topic. skip to section "Fig 4 only" to produce figures 3, 4 using these processed
# data. 

rm(list = ls()); gc()
library(dplyr); library(ggplot2)

# download files from google drive 
googleDrivePath <- "WHA_minutes/classify_output/roberta/5-5-25interpretability/"
localPath <- "./IndustryStandards/outputs/GEEexports/5-5-25roberta/"

topicList <- c("infectious", "medaccess", "universal", "intellectual", "nutrition", "tobaccoalcohol", "noncommunicable")

for (t in 1:length(topicList)) {
  fileList <- googledrive::drive_ls(paste0(googleDrivePath, topicList[t]))
  
  for (i in 1:nrow(fileList)) {
    cat(i, ", ")
    if (i == 1 & !dir.exists(paste0(localPath, topicList[t]))) {
      dir.create(paste0(localPath, topicList[t]), recursive = TRUE)
    }
    googledrive::drive_download(paste0(googleDrivePath, topicList[t], "/", fileList$name[i]),
                                path = paste0(localPath, topicList[t], "/", fileList$name[i])
                                # , overwrite = TRUE
    )
  }
}

######## generate lists 
for (topic in topicList) {
  downloadedFiles <- list.files(paste0(localPath, topic, "/"))
  
  manifest <- data.frame(file = downloadedFiles, numTokens = NA, startRow = NA, score = NA)
  startLine <- 1
  allTokens <- data.frame(tokens = rep(NA, 70000), score = NA) # set up empty data frame
  
  for (i in 1:length(downloadedFiles)) {
    # cat(i, ", ")
    tmpFile <- read.csv(paste0(localPath, topic, "/", downloadedFiles[i]), header = FALSE)
    numTokens <- nrow(tmpFile)
    
    manifest$numTokens[i] <- numTokens
    manifest$startRow[i] <- startLine
    manifest$score[i] <- sum(tmpFile$V2)
    
    allTokens[startLine:(startLine + numTokens - 1), ] <- tmpFile
    
    startLine <- startLine + numTokens
  }
  
  tokenStats <- allTokens %>%
    group_by(tokens) %>%
    summarize(count = n(),
              meanScore = mean(score))
  
  # write.csv(tokenStats, file = paste0("./outputs/IG_summary_", topic, ".csv"), row.names = FALSE)
  print(paste0("Top 20 tokens contributing to being classified as ", topic))
  tmp <- tokenStats %>%
    filter(count > 8) %>% # only consider top 20% of tokens that appeared the most (these appeared at least 9 times; ignore other rare tokens)
    arrange(-meanScore)# %>%
  tmp %>%
    print(n = 20)
  cat(tmp$tokens[tmp$tokens != ""][1:10], sep = "\\\\", "\n")
  
  print(paste0("Top 20 tokens contributing to being not classified as ", topic))
  tmp <- tokenStats %>%
    filter(count > 8) %>%
    arrange(meanScore) #%>%
  # print(n = 20)
  tmp %>%
    print(n = 20)
  cat(tmp$tokens[tmp$tokens != ""][1:10], sep = "\\\\", "\n")
  
  tmp <- tokenStats %>%
    filter(count > 8) #%>%
  # arrange(meanScore)
  
  print(paste0("20 most uninformative tokens"))
  tmp[(abs(tmp$meanScore) < .05), ] %>%
    arrange(abs(meanScore)) %>%
    print(n = 22)
}

################################## Fig 4 only ##################################
# only run this code to use intermediate data sets to produce figs 3 and 4 directly  
# NOTE: intermediate data sets are produced using the same for loop above (line 31),
# but uncommenting write.csv line (line 57), and commenting out the remaining lines
# in the loop (lines 58-82)
rm(list = ls()); gc()
library(dplyr)

topicList <- c("infectious", "medaccess", "universal", "intellectual", "nutrition", "tobaccoalcohol", "noncommunicable")

for (topic in topicList) {
  tokenStats <- read.csv(paste0("../data/processed/IG_summary_", topic, ".csv"))

  print(paste0("Top 20 tokens contributing to being classified as ", topic))
  tmp <- tokenStats %>%
    filter(count > 8) %>% # only consider top 20% of tokens that appeared the most (these appeared at least 9 times; ignore other rare tokens)
    arrange(-meanScore)# %>%
  tmp %>%
    print(n = 20)
  cat(tmp$tokens[tmp$tokens != ""][1:10], sep = "\\\\", "\n")
  
  print(paste0("Top 20 tokens contributing to being not classified as ", topic))
  tmp <- tokenStats %>%
    filter(count > 8) %>%
    arrange(meanScore) #%>%
  # print(n = 20)
  tmp %>%
    print(n = 20)
  cat(tmp$tokens[tmp$tokens != ""][1:10], sep = "\\\\", "\n")
  
  tmp <- tokenStats %>%
    filter(count > 8) #%>%
  # arrange(meanScore)
  
  print(paste0("20 most uninformative tokens"))
  tmp[(abs(tmp$meanScore) < .05), ] %>%
    arrange(abs(meanScore)) %>%
    print(n = 22)
}
