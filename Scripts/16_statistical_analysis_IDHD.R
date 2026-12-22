############################################################
# Script: 16_statistical_analysis_IDHD.R
#
# Exploratory statistical analysis of IDHD pre-post change.
############################################################

library(tidyverse)


# Load dataset

idhd_data <- read_csv(
  "Data/processed/IDHD_final.csv"
)


# Create output folder

dir.create(
  "Output/Statistics",
  recursive = TRUE,
  showWarnings = FALSE
)



############################################################
# 1. Descriptive summary
############################################################

idhd_summary <- idhd_data %>%
  summarise(
    
    n_total = n(),
    
    mean_pre = mean(
      IDHD_pre,
      na.rm = TRUE
    ),
    
    mean_post = mean(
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
    )
    
  )


print(idhd_summary)


write_csv(
  idhd_summary,
  "Output/Statistics/IDHD_summary.csv"
)



############################################################
# 2. Prepare paired dataset
############################################################

paired_data <- idhd_data %>%
  filter(
    !is.na(IDHD_pre),
    !is.na(IDHD_post)
  )


# Check complete cases

paired_data %>%
  summarise(
    complete_cases = n()
  ) %>%
  print()



############################################################
# 3. Normality test of change scores
############################################################

paired_data <- paired_data %>%
  mutate(
    change = IDHD_post - IDHD_pre
  )


shapiro_result <- shapiro.test(
  paired_data$change
)


print(shapiro_result)



# Save normality result

normality_table <- tibble(
  test = "Shapiro-Wilk",
  statistic = shapiro_result$statistic,
  p_value = shapiro_result$p.value
)


write_csv(
  normality_table,
  "Output/Statistics/IDHD_normality_test.csv"
)



############################################################
# 4. Paired t-test
############################################################

paired_t_test <- t.test(
  
  paired_data$IDHD_post,
  paired_data$IDHD_pre,
  
  paired = TRUE
  
)


print(paired_t_test)



# Save t-test results

t_test_table <- tibble(
  
  test = "Paired t-test",
  
  mean_difference = mean(
    paired_data$change
  ),
  
  statistic = paired_t_test$statistic,
  
  df = paired_t_test$parameter,
  
  p_value = paired_t_test$p.value,
  
  confidence_low = paired_t_test$conf.int[1],
  
  confidence_high = paired_t_test$conf.int[2]
  
)


write_csv(
  t_test_table,
  "Output/Statistics/IDHD_paired_t_test.csv"
)



############################################################
# 5. Wilcoxon signed-rank test
############################################################

wilcoxon_result <- wilcox.test(
  
  paired_data$IDHD_post,
  paired_data$IDHD_pre,
  
  paired = TRUE
  
)


print(wilcoxon_result)



wilcoxon_table <- tibble(
  
  test = "Wilcoxon signed-rank test",
  
  statistic = wilcoxon_result$statistic,
  
  p_value = wilcoxon_result$p.value
  
)


write_csv(
  wilcoxon_table,
  "Output/Statistics/IDHD_wilcoxon_test.csv"
)



############################################################
# 6. Effect size: Cohen's d paired
############################################################

cohen_d <- mean(
  paired_data$change
) /
  sd(
    paired_data$change
  )


effect_table <- tibble(
  
  effect = "Paired Cohen's d",
  
  value = cohen_d
  
)


print(effect_table)


write_csv(
  effect_table,
  "Output/Statistics/IDHD_effect_size.csv"
)



############################################################
# 7. Final results table
############################################################

final_results <- tibble(
  
  sample_size = nrow(paired_data),
  
  mean_IDHD_before = mean(
    paired_data$IDHD_pre
  ),
  
  mean_IDHD_after = mean(
    paired_data$IDHD_post
  ),
  
  mean_change = mean(
    paired_data$change
  ),
  
  cohens_d = cohen_d,
  
  t_test_p = paired_t_test$p.value,
  
  wilcoxon_p = wilcoxon_result$p.value
  
)


print(final_results)


write_csv(
  final_results,
  "Output/Statistics/IDHD_final_results.csv"
)