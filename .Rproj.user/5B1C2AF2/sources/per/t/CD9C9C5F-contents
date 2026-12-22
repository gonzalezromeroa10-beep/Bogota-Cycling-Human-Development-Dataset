############################################################
# Script: 07_statistical_analysis_PHDI.R
#
# Statistical analysis of the Perceived Human Development
# Index (PHDI)
#
# Analyses:
# - Normality test
# - Paired t-test
# - Wilcoxon signed-rank test
# - Paired Cohen's d
############################################################


library(tidyverse)
library(rstatix)



############################################################
# 1. Load data
############################################################


PHDI_data <- read_csv(
  "Data/processed/PHDI_final.csv",
  show_col_types = FALSE
)



############################################################
# 2. Prepare complete cases
############################################################


PHDI_complete <- PHDI_data %>%
  
  select(
    PHDI_pre,
    PHDI_post
  ) %>%
  
  drop_na()



print(
  tibble(
    complete_cases = nrow(PHDI_complete)
  )
)



############################################################
# 3. Calculate individual differences
############################################################


PHDI_complete <- PHDI_complete %>%
  
  mutate(
    difference = PHDI_post - PHDI_pre
  )



print(
  summary(PHDI_complete$difference)
)



############################################################
# 4. Normality test
############################################################


normality_test <- shapiro_test(
  PHDI_complete$difference
)



print(normality_test)



############################################################
# 5. Paired t-test
############################################################


paired_t_test <- t.test(
  
  PHDI_complete$PHDI_post,
  
  PHDI_complete$PHDI_pre,
  
  paired = TRUE
  
)



print(paired_t_test)



############################################################
# 6. Wilcoxon signed-rank test
############################################################


wilcoxon_test <- wilcox.test(
  
  PHDI_complete$PHDI_post,
  
  PHDI_complete$PHDI_pre,
  
  paired = TRUE
  
)



print(wilcoxon_test)



############################################################
# 7. Paired Cohen's d
############################################################


mean_difference <- mean(
  PHDI_complete$difference
)


sd_difference <- sd(
  PHDI_complete$difference
)



cohens_d_value <- mean_difference / sd_difference



effect_size <- tibble(
  
  measure = "Paired Cohen's d",
  
  estimate = cohens_d_value
  
)



print(effect_size)



############################################################
# 8. Create export tables
############################################################


# t-test table

t_test_table <- tibble(
  
  statistic = unname(
    paired_t_test$statistic
  ),
  
  degrees_freedom = unname(
    paired_t_test$parameter
  ),
  
  p_value = paired_t_test$p.value,
  
  mean_difference = mean_difference,
  
  confidence_interval_low = paired_t_test$conf.int[1],
  
  confidence_interval_high = paired_t_test$conf.int[2]
  
)



print(t_test_table)



# Wilcoxon table

wilcoxon_table <- tibble(
  
  statistic = unname(
    wilcoxon_test$statistic
  ),
  
  p_value = wilcoxon_test$p.value
  
)



print(wilcoxon_table)



############################################################
# 9. Export results
############################################################


dir.create(
  
  "Output/Statistics",
  
  recursive = TRUE,
  
  showWarnings = FALSE
  
)



write_csv(
  
  t_test_table,
  
  "Output/Statistics/PHDI_paired_t_test.csv"
  
)



write_csv(
  
  wilcoxon_table,
  
  "Output/Statistics/PHDI_wilcoxon_test.csv"
  
)



write_csv(
  
  effect_size,
  
  "Output/Statistics/PHDI_effect_size.csv"
  
)



write_csv(
  
  normality_test,
  
  "Output/Statistics/PHDI_normality_test.csv"
  
)



############################################################
# END
############################################################