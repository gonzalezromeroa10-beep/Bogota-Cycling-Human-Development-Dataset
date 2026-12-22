############################################################
# Script: 17_dimension_statistical_analysis.R
#
# Exploratory statistical analysis by IDHD dimension.
############################################################

library(tidyverse)


# Load data

idhd_data <- read_csv(
  "Data/processed/idhd_dimensions.csv"
)


# Create output folder

dir.create(
  "Output/Statistics",
  recursive = TRUE,
  showWarnings = FALSE
)



############################################################
# Function for paired analysis
############################################################

analyze_dimension <- function(pre, post, name){
  
  data <- tibble(
    pre = pre,
    post = post
  ) %>%
    filter(
      !is.na(pre),
      !is.na(post)
    ) %>%
    mutate(
      change = post - pre
    )
  
  
  t_result <- t.test(
    data$post,
    data$pre,
    paired = TRUE
  )
  
  
  w_result <- wilcox.test(
    data$post,
    data$pre,
    paired = TRUE
  )
  
  
  cohen_d <- mean(data$change) /
    sd(data$change)
  
  
  tibble(
    dimension = name,
    n = nrow(data),
    mean_pre = mean(data$pre),
    mean_post = mean(data$post),
    mean_change = mean(data$change),
    t_value = as.numeric(t_result$statistic),
    t_p_value = t_result$p.value,
    wilcoxon_p = w_result$p.value,
    cohens_d = cohen_d
  )
}



############################################################
# Run analysis
############################################################

dimension_results <- bind_rows(
  
  analyze_dimension(
    idhd_data$psychological_wellbeing_pre,
    idhd_data$psychological_wellbeing_post,
    "Psychological Well-being"
  ),
  
  analyze_dimension(
    idhd_data$social_capital_pre,
    idhd_data$social_capital_post,
    "Social Capital"
  ),
  
  analyze_dimension(
    idhd_data$personal_development_pre,
    idhd_data$personal_development_post,
    "Personal Development"
  )
)



print(dimension_results)



write_csv(
  dimension_results,
  "Output/Statistics/IDHD_dimension_statistics.csv"
)