############################################################
# Script: 05_descriptive_PHDI.R
#
# Descriptive analysis of the Perceived Human Development Index
#
# Outputs:
# - Global PHDI descriptive statistics
# - Dimension descriptive statistics
# - Pre-post changes
############################################################


library(tidyverse)



############################################################
# 1. Load PHDI dataset
############################################################


PHDI_data <- read_csv(
  "Data/processed/PHDI_final.csv",
  show_col_types = FALSE
)



############################################################
# 2. Global PHDI descriptive statistics
############################################################


PHDI_summary <- tibble(
  
  measure = c(
    "PHDI before cycling team participation",
    "PHDI after cycling team participation",
    "Change in PHDI"
  ),
  
  
  mean = c(
    mean(PHDI_data$PHDI_pre, na.rm = TRUE),
    mean(PHDI_data$PHDI_post, na.rm = TRUE),
    mean(PHDI_data$Cambio_PHDI, na.rm = TRUE)
  ),
  
  
  sd = c(
    sd(PHDI_data$PHDI_pre, na.rm = TRUE),
    sd(PHDI_data$PHDI_post, na.rm = TRUE),
    sd(PHDI_data$Cambio_PHDI, na.rm = TRUE)
  ),
  
  
  minimum = c(
    min(PHDI_data$PHDI_pre, na.rm = TRUE),
    min(PHDI_data$PHDI_post, na.rm = TRUE),
    min(PHDI_data$Cambio_PHDI, na.rm = TRUE)
  ),
  
  
  maximum = c(
    max(PHDI_data$PHDI_pre, na.rm = TRUE),
    max(PHDI_data$PHDI_post, na.rm = TRUE),
    max(PHDI_data$Cambio_PHDI, na.rm = TRUE)
  ),
  
  
  n = c(
    sum(!is.na(PHDI_data$PHDI_pre)),
    sum(!is.na(PHDI_data$PHDI_post)),
    sum(!is.na(PHDI_data$Cambio_PHDI))
  )
  
)



print(PHDI_summary)



############################################################
# 3. Dimension descriptive statistics
############################################################


dimension_summary <- tibble(
  
  dimension = c(
    "Psychological Well-being",
    "Social Capital",
    "Personal Development"
  ),
  
  
  pre_mean = c(
    mean(PHDI_data$Psychological_Wellbeing_pre, na.rm = TRUE),
    mean(PHDI_data$Social_Capital_pre, na.rm = TRUE),
    mean(PHDI_data$Personal_Development_pre, na.rm = TRUE)
  ),
  
  
  post_mean = c(
    mean(PHDI_data$Psychological_Wellbeing_post, na.rm = TRUE),
    mean(PHDI_data$Social_Capital_post, na.rm = TRUE),
    mean(PHDI_data$Personal_Development_post, na.rm = TRUE)
  ),
  
  
  change = c(
    mean(
      PHDI_data$Psychological_Wellbeing_post -
        PHDI_data$Psychological_Wellbeing_pre,
      na.rm = TRUE
    ),
    
    mean(
      PHDI_data$Social_Capital_post -
        PHDI_data$Social_Capital_pre,
      na.rm = TRUE
    ),
    
    mean(
      PHDI_data$Personal_Development_post -
        PHDI_data$Personal_Development_pre,
      na.rm = TRUE
    )
  )
  
)



print(dimension_summary)



############################################################
# 4. Export results
############################################################


dir.create(
  "Output/Tables",
  recursive = TRUE,
  showWarnings = FALSE
)



write_csv(
  PHDI_summary,
  "Output/Tables/Table1_PHDI_descriptive_statistics.csv"
)


write_csv(
  dimension_summary,
  "Output/Tables/Table2_PHDI_dimensions.csv"
)



############################################################
# End
############################################################