############################################################
# Script: 02_create_dictionary.R
#
# Creates the master data dictionary with metadata
# and classification fields for each survey variable.
############################################################

library(tidyverse)
library(writexl)

# Import variable list
variables <- read_csv("Output/variable_list.csv")

# Create dictionary structure
dictionary <- variables %>%
  mutate(
    label = "",
    dimension = "",
    role = "",
    scale = "",
    variable_type = "",
    source_block = "",
    include_IDHD = "",
    notes = ""
  )

# Export dictionary files
write_csv(dictionary, "Documentation/data_dictionary.csv")

write_xlsx(dictionary, "Documentation/data_dictionary.xlsx")

# Check structure
glimpse(dictionary)