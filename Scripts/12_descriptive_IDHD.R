############################################################
# Script: 12_descriptive_IDHD.R
#
# Describes the distribution of the exploratory IDHD.
############################################################

library(tidyverse)


# Load final IDHD dataset

idhd_data <- read_csv(
  "Data/processed/IDHD_final.csv"
)


# Descriptive statistics of the index

IDHD_summary <- idhd_data %>%
  summarise(
    
    n = n(),
    
    mean_IDHD_pre = mean(
      IDHD_pre,
      na.rm = TRUE
    ),
    
    mean_IDHD_post = mean(
      IDHD_post,
      na.rm = TRUE
    ),
    
    mean_change = mean(
      Cambio_IDHD,
      na.rm = TRUE
    ),
    
    sd_change = sd(
      Cambio_IDHD,
      na.rm = TRUE
    ),
    
    min_change = min(
      Cambio_IDHD,
      na.rm = TRUE
    ),
    
    max_change = max(
      Cambio_IDHD,
      na.rm = TRUE
    )
  )


# Display results

IDHD_summary


# Export descriptive results

write_csv(
  IDHD_summary,
  "Output/IDHD_descriptive_summary.csv"
)