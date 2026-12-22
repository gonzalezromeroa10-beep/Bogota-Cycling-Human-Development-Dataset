############################################################
# Script: 08_prepare_IDHD_dataset.R
#
# Creates the analytical dataset for the IDHD construction.
############################################################

library(tidyverse)
library(janitor)


# Load cleaned survey data

data_clean <- read_csv(
  "Data/raw/encuesta_original.csv"
) %>%
  clean_names()


# Load final data dictionary

idhd_variables <- read_csv(
  "Documentation/data_dictionary_final.csv"
)


# Select IDHD variables

idhd_variables <- idhd_variables %>%
  filter(
    include_IDHD == "YES"
  )


# Review selected variables

idhd_variables %>%
  select(
    variable_name,
    dimension,
    role
  )


# Create analytical dataset

idhd_data <- data_clean %>%
  select(
    all_of(idhd_variables$variable_name)
  )


# Create processed data folder

dir.create(
  "Data/processed",
  recursive = TRUE,
  showWarnings = FALSE
)


# Export analytical dataset

write_csv(
  idhd_data,
  "Data/processed/idhd_dataset.csv"
)


# Check final structure

glimpse(idhd_data)