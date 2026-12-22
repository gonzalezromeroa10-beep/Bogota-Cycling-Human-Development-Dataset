############################################################
# Script: 14_visualizations_IDHD.R
#
# Creates visualizations for the exploratory IDHD analysis.
############################################################

library(tidyverse)


# Load datasets

dimension_summary <- read_csv(
  "Output/IDHD_dimension_summary.csv"
)

idhd_data <- read_csv(
  "Data/processed/IDHD_final.csv"
)


# Create figures folder

dir.create(
  "Output/Figures",
  recursive = TRUE,
  showWarnings = FALSE
)


############################################################
# Basic IDHD check
############################################################

idhd_data %>%
  select(
    IDHD_pre,
    IDHD_post,
    Cambio_IDHD
  ) %>%
  summary() %>%
  print()



############################################################
# Figure 1
# Change by IDHD dimension
############################################################

dimension_long <- dimension_summary %>%
  pivot_longer(
    cols = c(pre, post),
    names_to = "time",
    values_to = "score"
  )


figure1 <- ggplot(
  dimension_long,
  aes(
    x = time,
    y = score,
    group = dimension
  )
) +
  geom_line(
    linewidth = 1
  ) +
  geom_point(
    size = 3
  ) +
  facet_wrap(
    ~dimension
  ) +
  scale_y_continuous(
    limits = c(1,5)
  ) +
  labs(
    title = "Changes in perceived human development dimensions",
    x = "",
    y = "Mean score (1-5)"
  ) +
  theme_minimal()


print(figure1)


ggsave(
  "Output/Figures/Figure1_dimension_change.png",
  figure1,
  width = 8,
  height = 5,
  dpi = 300
)



############################################################
# Figure 2
# Individual IDHD changes
############################################################

idhd_long <- idhd_data %>%
  select(
    IDHD_pre,
    IDHD_post
  ) %>%
  mutate(
    participant = row_number()
  ) %>%
  pivot_longer(
    cols = c(IDHD_pre, IDHD_post),
    names_to = "time",
    values_to = "score"
  )


figure2 <- ggplot(
  idhd_long,
  aes(
    x = time,
    y = score,
    group = participant
  )
) +
  geom_line(
    alpha = 0.5
  ) +
  geom_point(
    size = 2
  ) +
  scale_y_continuous(
    limits = c(1,5)
  ) +
  labs(
    title = "Individual changes in IDHD scores",
    x = "",
    y = "IDHD score (1-5)"
  ) +
  theme_minimal()


print(figure2)


ggsave(
  "Output/Figures/Figure2_individual_change.png",
  figure2,
  width = 7,
  height = 5,
  dpi = 300
)



############################################################
# Figure 3
# Distribution of IDHD change
############################################################

idhd_data %>%
  summarise(
    missing_change = sum(is.na(Cambio_IDHD))
  ) %>%
  print()


figure3 <- ggplot(
  idhd_data %>% 
    filter(
      !is.na(Cambio_IDHD)
    ),
  aes(
    x = Cambio_IDHD
  )
) +
  geom_histogram(
    bins = 10
  ) +
  geom_vline(
    xintercept = 0,
    linetype = "dashed"
  ) +
  labs(
    title = "Distribution of IDHD change",
    x = "Change in IDHD score",
    y = "Number of participants"
  ) +
  theme_minimal()


print(figure3)


ggsave(
  "Output/Figures/Figure3_IDHD_change_distribution.png",
  figure3,
  width = 7,
  height = 5,
  dpi = 300
)