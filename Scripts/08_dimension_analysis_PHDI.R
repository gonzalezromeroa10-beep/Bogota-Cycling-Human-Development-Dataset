############################################################
# Script: 08_dimension_analysis_PHDI.R
#
# Dimension-level analysis of the Perceived Human Development
# Index (PHDI)
#
# Dimensions:
# - Psychological Well-being
# - Social Capital
# - Personal Development
############################################################


library(tidyverse)



############################################################
# 1. Load data
############################################################


PHDI_data <- read_csv(
  "Data/processed/PHDI_final.csv",
  show_col_types = FALSE
)



############################################################
# 2. Function for paired analysis
############################################################


analyze_dimension <- function(pre, post, name){
  
  
  data <- tibble(
    
    pre = pre,
    
    post = post
    
  ) %>%
    
    drop_na()
  
  
  
  difference <- data$post - data$pre
  
  
  
  t_result <- t.test(
    
    data$post,
    
    data$pre,
    
    paired = TRUE
    
  )
  
  
  
  d_value <- mean(difference) / sd(difference)
  
  
  
  tibble(
    
    dimension = name,
    
    n = nrow(data),
    
    pre_mean = mean(data$pre),
    
    post_mean = mean(data$post),
    
    mean_change = mean(difference),
    
    t_value = unname(t_result$statistic),
    
    df = unname(t_result$parameter),
    
    p_value = t_result$p.value,
    
    cohens_d = d_value
    
  )
  
  
}



############################################################
# 3. Run dimension analyses
############################################################


dimension_results <- bind_rows(
  
  
  analyze_dimension(
    
    PHDI_data$Psychological_Wellbeing_pre,
    
    PHDI_data$Psychological_Wellbeing_post,
    
    "Psychological Well-being"
    
  ),
  
  
  
  analyze_dimension(
    
    PHDI_data$Social_Capital_pre,
    
    PHDI_data$Social_Capital_post,
    
    "Social Capital"
    
  ),
  
  
  
  analyze_dimension(
    
    PHDI_data$Personal_Development_pre,
    
    PHDI_data$Personal_Development_post,
    
    "Personal Development"
    
  )
  
  
)



############################################################
# 4. Print results
############################################################


print(dimension_results)



############################################################
# 5. Export
############################################################


dir.create(
  
  "Output/Statistics",
  
  recursive = TRUE,
  
  showWarnings = FALSE
  
)



write_csv(
  
  dimension_results,
  
  "Output/Statistics/PHDI_dimension_statistics.csv"
  
)



############################################################
# END
############################################################