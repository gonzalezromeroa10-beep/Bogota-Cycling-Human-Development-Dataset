############################################################
# Script: 13_descriptive_dimensions.R
#
# Describes changes across IDHD dimensions.
############################################################

library(tidyverse)


# Load IDHD dimensions dataset

idhd_data <- read_csv(
  "Data/processed/idhd_dimensions.csv"
)


# Calculate dimension summaries

dimension_summary <- tibble(
  
  dimension = c(
    "Psychological wellbeing",
    "Social capital",
    "Personal development"
  ),
  
  pre = c(
    mean(idhd_data$psychological_wellbeing_pre, na.rm = TRUE),
    mean(idhd_data$social_capital_pre, na.rm = TRUE),
    mean(idhd_data$personal_development_pre, na.rm = TRUE)
  ),
  
  post = c(
    mean(idhd_data$psychological_wellbeing_post, na.rm = TRUE),
    mean(idhd_data$social_capital_post, na.rm = TRUE),
    mean(idhd_data$personal_development_post, na.rm = TRUE)
  )
)


# Calculate change

dimension_summary <- dimension_summary %>%
  mutate(
    change = post - pre
  )


# Export summary

write_csv(
  dimension_summary,
  "Output/IDHD_dimension_summary.csv"
)


dimension_summary