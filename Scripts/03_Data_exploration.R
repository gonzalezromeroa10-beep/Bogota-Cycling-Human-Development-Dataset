############################################################
# Script: 03_data_exploration.R
#
# Explores dataset structure, missing values and
# variable characteristics.
############################################################

library(tidyverse)
library(skimr)

# Load cleaned dataset
data_clean <- read_csv(
  "Data/raw/encuesta_original.csv"
) %>%
  janitor::clean_names()

# General structure
glimpse(data_clean)

# Summary statistics
skim(data_clean)

# Missing values by variable
missing_data <- data_clean %>%
  summarise(
    across(
      everything(),
      ~sum(is.na(.))
    )
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "variable",
    values_to = "missing_values"
  )

# Export missing values report
write_csv(
  missing_data,
  "Output/missing_values_report.csv"
)