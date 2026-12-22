############################################################
# Script: 11_calculate_IDHD.R
#
# Calculates the exploratory Human Development Index
# for cyclists (IDHD).
############################################################

library(tidyverse)


# Load dataset with dimensions

idhd_data <- read_csv(
  "Data/processed/idhd_dimensions.csv"
)


# Calculate IDHD before and after joining the team

idhd_data <- idhd_data %>%
  mutate(
    
    IDHD_pre = rowMeans(
      select(
        .,
        psychological_wellbeing_pre,
        social_capital_pre,
        personal_development_pre
      ),
      na.rm = TRUE
    ),
    
    IDHD_post = rowMeans(
      select(
        .,
        psychological_wellbeing_post,
        social_capital_post,
        personal_development_post
      ),
      na.rm = TRUE
    ),
    
    Cambio_IDHD = IDHD_post - IDHD_pre
  )


# Export final IDHD dataset

write_csv(
  idhd_data,
  "Data/processed/IDHD_final.csv"
)


# Review index results

idhd_data %>%
  select(
    IDHD_pre,
    IDHD_post,
    Cambio_IDHD
  ) %>%
  summary()