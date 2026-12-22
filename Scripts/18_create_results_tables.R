############################################################
# Script: 18_create_results_tables.R
#
# Creates publication-ready tables for IDHD results.
############################################################

library(tidyverse)


# Load results

idhd_summary <- read_csv(
  "Output/Statistics/IDHD_summary.csv"
)

dimension_results <- read_csv(
  "Output/Statistics/IDHD_dimension_statistics.csv"
)


# Create tables folder

dir.create(
  "Output/Tables",
  recursive = TRUE,
  showWarnings = FALSE
)



############################################################
# Table 1
# Overall IDHD descriptive results
############################################################

table1 <- idhd_summary %>%
  select(
    n_total,
    mean_pre,
    mean_post,
    mean_change,
    sd_change
  )


print(table1)


write_csv(
  table1,
  "Output/Tables/Table1_IDHD_descriptive.csv"
)



############################################################
# Table 2
# Dimension results
############################################################

table2 <- dimension_results %>%
  select(
    dimension,
    n,
    mean_pre,
    mean_post,
    mean_change,
    cohens_d,
    t_p_value,
    wilcoxon_p
  )


print(table2)


write_csv(
  table2,
  "Output/Tables/Table2_dimension_results.csv"
)



############################################################
# Table 3
# Publication format
############################################################

table3 <- dimension_results %>%
  mutate(
    result =
      paste0(
        round(mean_pre,2),
        " → ",
        round(mean_post,2),
        " (Δ=",
        round(mean_change,2),
        ")"
      )
  ) %>%
  select(
    dimension,
    result,
    cohens_d,
    t_p_value
  )


print(table3)


write_csv(
  table3,
  "Output/Tables/Table3_publication_format.csv"
)