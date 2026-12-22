############################################################
# Script: 15_publication_visualizations.R
#
# Final publication-style visualizations for IDHD analysis.
############################################################

library(tidyverse)


# Load data

dimension_summary <- read_csv(
  "Output/IDHD_dimension_summary.csv"
)

idhd_data <- read_csv(
  "Data/processed/IDHD_final.csv"
)


# Create output folder

dir.create(
  "Output/Figures_publication",
  recursive = TRUE,
  showWarnings = FALSE
)



############################################################
# Figure 1
# IDHD dimensions before and after participation
############################################################


dimension_long <- dimension_summary %>%
  pivot_longer(
    cols = c(pre, post),
    names_to = "time",
    values_to = "score"
  ) %>%
  mutate(
    time = factor(
      time,
      levels = c("pre","post"),
      labels = c(
        "Before",
        "After"
      )
    ),
    dimension = recode(
      dimension,
      "Personal development" = "Personal Development",
      "Psychological wellbeing" = "Psychological Well-being",
      "Social capital" = "Social Capital"
    )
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
    size = 4
  ) +
  geom_text(
    aes(
      label = round(score,2)
    ),
    vjust = -1
  ) +
  facet_wrap(
    ~dimension,
    ncol = 1
  ) +
  scale_y_continuous(
    limits = c(1,5)
  ) +
  labs(
    title = "Changes in perceived human development dimensions",
    subtitle = "Before and after cycling team participation",
    x = "",
    y = "Mean score (1-5)"
  ) +
  theme_minimal(
    base_size = 13
  )


print(figure1)


ggsave(
  "Output/Figures_publication/Figure1_dimensions_change.png",
  figure1,
  width = 7,
  height = 8,
  dpi = 300
)



############################################################
# Figure 2
# Individual IDHD trajectories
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
  ) %>%
  mutate(
    time = factor(
      time,
      levels = c(
        "IDHD_pre",
        "IDHD_post"
      ),
      labels = c(
        "Before",
        "After"
      )
    )
  )


mean_change <- idhd_long %>%
  group_by(time) %>%
  summarise(
    mean_score = mean(
      score,
      na.rm = TRUE
    )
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
    alpha = 0.35
  ) +
  geom_point(
    size = 2
  ) +
  geom_line(
    data = mean_change,
    aes(
      x = time,
      y = mean_score,
      group = 1
    ),
    linewidth = 1.3
  ) +
  geom_point(
    data = mean_change,
    aes(
      x = time,
      y = mean_score
    ),
    size = 4,
    inherit.aes = FALSE
  ) +
  geom_text(
    data = mean_change,
    aes(
      x = time,
      y = mean_score,
      label = round(mean_score,2)
    ),
    vjust = -2,
    inherit.aes = FALSE
  ) +
  scale_y_continuous(
    limits = c(1,5)
  ) +
  labs(
    title = "Individual trajectories of perceived human development",
    subtitle = "Participant changes before and after cycling team participation",
    x = "",
    y = "IDHD score (1-5)"
  ) +
  theme_minimal(
    base_size = 13
  )


print(figure2)


ggsave(
  "Output/Figures_publication/Figure2_individual_change.png",
  figure2,
  width = 8,
  height = 5,
  dpi = 300
)



############################################################
# Figure 3
# Individual IDHD change distribution
############################################################


change_data <- idhd_data %>%
  filter(
    !is.na(Cambio_IDHD)
  ) %>%
  arrange(
    Cambio_IDHD
  ) %>%
  mutate(
    participant_order = row_number()
  )


figure3 <- ggplot(
  change_data,
  aes(
    x = Cambio_IDHD,
    y = participant_order
  )
) +
  geom_point(
    size = 3
  ) +
  geom_vline(
    xintercept = 0,
    linetype = "dashed"
  ) +
  labs(
    title = "Individual changes in IDHD",
    subtitle = paste(
      "Distribution of change scores among",
      nrow(change_data),
      "participants"
    ),
    x = "Change in IDHD score",
    y = ""
  ) +
  theme_minimal(
    base_size = 13
  ) +
  theme(
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank()
  )


print(figure3)


ggsave(
  "Output/Figures_publication/Figure3_change_distribution.png",
  figure3,
  width = 8,
  height = 5,
  dpi = 300
)