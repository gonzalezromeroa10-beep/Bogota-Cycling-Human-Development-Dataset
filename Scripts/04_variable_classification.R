############################################################
# Script: 04_variable_classification.R
#
# Classifies survey variables according to their
# conceptual and analytical role.
############################################################

library(tidyverse)

# Load data dictionary
dictionary <- read_csv(
  "Documentation/data_dictionary.csv"
)

# View variables
View(dictionary)

# Export classification template
write_csv(
  dictionary,
  "Documentation/data_dictionary_v1.csv"
)