# 01_import_clean.R

library(tidyverse)
library(janitor)

data_raw <- read_csv(
  "Data/raw/encuesta_original.csv"
)

data_clean <- data_raw %>%
  clean_names()

glimpse(data_clean)

names(data_clean)

variable_list <- tibble(
  original_position = 1:length(names(data_clean)),
  variable_name = names(data_clean)
)

write_csv(
  variable_list,
  "Output/variable_list.csv"
)