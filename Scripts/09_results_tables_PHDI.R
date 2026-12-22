############################################################
# Script: 09_results_tables_PHDI.R
#
# Creation of final tables for manuscript
#
# Outputs:
# Table 1 - PHDI descriptive statistics
# Table 2 - Dimension changes
# Table 3 - Statistical tests
############################################################


library(tidyverse)



############################################################
# 1. Load previous results
############################################################


PHDI_summary <- read_csv(
  
  "Output/Tables/Table1_PHDI_descriptive_statistics.csv",
  
  show_col_types = FALSE
  
)



dimension_summary <- read_csv(
  
  "Output/Tables/Table2_PHDI_dimensions.csv",
  
  show_col_types = FALSE
  
)



t_test <- read_csv(
  
  "Output/Statistics/PHDI_paired_t_test.csv",
  
  show_col_types = FALSE
  
)



wilcoxon <- read_csv(
  
  "Output/Statistics/PHDI_wilcoxon_test.csv",
  
  show_col_types = FALSE
  
)



effect_size <- read_csv(
  
  "Output/Statistics/PHDI_effect_size.csv",
  
  show_col_types = FALSE
  
)



dimension_statistics <- read_csv(
  
  "Output/Statistics/PHDI_dimension_statistics.csv",
  
  show_col_types = FALSE
  
)



############################################################
# TABLE 1
# Global PHDI descriptive statistics
############################################################


table1 <- PHDI_summary %>%
  
  mutate(
    
    Mean = round(mean,2),
    
    SD = round(sd,2)
    
  ) %>%
  
  select(
    
    measure,
    
    Mean,
    
    SD,
    
    n
    
  )



print(table1)



############################################################
# TABLE 2
# Dimension changes
############################################################


table2 <- dimension_summary %>%
  
  mutate(
    
    Pre = round(pre_mean,2),
    
    Post = round(post_mean,2),
    
    Change = round(change,2)
    
  ) %>%
  
  select(
    
    dimension,
    
    Pre,
    
    Post,
    
    Change
    
  )



print(table2)



############################################################
# TABLE 3
# Statistical results
############################################################


table3 <- tibble(
  
  Analysis = c(
    
    "Paired t-test",
    
    "Wilcoxon signed-rank",
    
    "Paired Cohen's d"
    
  ),
  
  Statistic = c(
    
    round(t_test$statistic,3),
    
    round(wilcoxon$statistic,3),
    
    NA
    
  ),
  
  P_value = c(
    
    round(t_test$p_value,5),
    
    round(wilcoxon$p_value,5),
    
    NA
    
  ),
  
  Effect_size = c(
    
    NA,
    
    NA,
    
    round(effect_size$estimate,2)
    
  )
  
)



print(table3)



############################################################
# TABLE 4
# Dimension statistical analysis
############################################################


table4 <- dimension_statistics %>%
  
  mutate(
    
    pre_mean = round(pre_mean,2),
    
    post_mean = round(post_mean,2),
    
    mean_change = round(mean_change,2),
    
    p_value = round(p_value,5),
    
    cohens_d = round(cohens_d,2)
    
  )



print(table4)



############################################################
# Export final manuscript tables
############################################################


dir.create(
  
  "Output/Manuscript_Tables",
  
  recursive = TRUE,
  
  showWarnings = FALSE
  
)



write_csv(
  
  table1,
  
  "Output/Manuscript_Tables/Table1_PHDI_descriptive.csv"
  
)



write_csv(
  
  table2,
  
  "Output/Manuscript_Tables/Table2_PHDI_dimensions.csv"
  
)



write_csv(
  
  table3,
  
  "Output/Manuscript_Tables/Table3_PHDI_statistics.csv"
  
)



write_csv(
  
  table4,
  
  "Output/Manuscript_Tables/Table4_dimension_statistics.csv"
  
)



############################################################
# END
############################################################