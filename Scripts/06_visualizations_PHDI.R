############################################################
# Script: 06_visualizations_PHDI.R
#
# Publication-quality figures for the
# Perceived Human Development Index (PHDI)
############################################################


library(tidyverse)



############################################################
# 1. Load data
############################################################


PHDI_data <- read_csv(
  "Data/processed/PHDI_final.csv",
  show_col_types = FALSE
)



dir.create(
  "Output/Figures",
  recursive = TRUE,
  showWarnings = FALSE
)



############################################################
# FIGURE 1
# Dimension changes: Before vs After
############################################################


dimension_long <- tibble(
  
  dimension = rep(
    c(
      "Psychological Well-being",
      "Social Capital",
      "Personal Development"
    ),
    each = 2
  ),
  
  
  time = rep(
    c(
      "Before",
      "After"
    ),
    times = 3
  ),
  
  
  score = c(
    
    mean(PHDI_data$Psychological_Wellbeing_pre, na.rm = TRUE),
    mean(PHDI_data$Psychological_Wellbeing_post, na.rm = TRUE),
    
    mean(PHDI_data$Social_Capital_pre, na.rm = TRUE),
    mean(PHDI_data$Social_Capital_post, na.rm = TRUE),
    
    mean(PHDI_data$Personal_Development_pre, na.rm = TRUE),
    mean(PHDI_data$Personal_Development_post, na.rm = TRUE)
    
  )
  
)



dimension_long$time <- factor(
  dimension_long$time,
  levels = c(
    "Before",
    "After"
  )
)



dimension_long$dimension <- factor(
  dimension_long$dimension,
  levels = c(
    "Psychological Well-being",
    "Social Capital",
    "Personal Development"
  )
)



figure1 <- ggplot(
  dimension_long,
  aes(
    x = time,
    y = score,
    group = 1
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
    vjust = -1,
    size = 4
  ) +
  
  facet_wrap(
    ~dimension
  ) +
  
  scale_y_continuous(
    limits = c(1,5)
  ) +
  
  labs(
    title = "Changes in perceived human development dimensions",
    subtitle = "Before and after participation in cycling sport",
    x = NULL,
    y = "Mean score (1-5)"
  ) +
  
  theme_classic()



print(figure1)



ggsave(
  "Output/Figures/Figure1_PHDI_dimensions.png",
  figure1,
  width = 8,
  height = 5,
  dpi = 300
)




############################################################
# FIGURE 2
# Individual PHDI change dot plot
############################################################


change_plot <- PHDI_data %>%
  
  mutate(
    participant = row_number()
  ) %>%
  
  select(
    participant,
    Cambio_PHDI
  ) %>%
  
  filter(
    !is.na(Cambio_PHDI)
  ) %>%
  
  arrange(
    Cambio_PHDI
  )



figure2 <- ggplot(
  change_plot,
  aes(
    x = Cambio_PHDI,
    y = reorder(
      participant,
      Cambio_PHDI
    )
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
    
    title = "Individual changes in perceived human development",
    
    subtitle = "Positive values indicate higher post-participation scores",
    
    x = "Change in PHDI score",
    
    y = "Participant"
    
  ) +
  
  theme_classic()



print(figure2)



ggsave(
  "Output/Figures/Figure2_individual_PHDI_change.png",
  figure2,
  width = 8,
  height = 6,
  dpi = 300
)




############################################################
# FIGURE 3
# Heatmap of PHDI dimension changes
############################################################


heatmap_data <- tibble(
  
  dimension = c(
    "Psychological Well-being",
    "Social Capital",
    "Personal Development"
  ),
  
  change = c(
    
    mean(
      PHDI_data$Psychological_Wellbeing_post -
        PHDI_data$Psychological_Wellbeing_pre,
      na.rm = TRUE
    ),
    
    mean(
      PHDI_data$Social_Capital_post -
        PHDI_data$Social_Capital_pre,
      na.rm = TRUE
    ),
    
    mean(
      PHDI_data$Personal_Development_post -
        PHDI_data$Personal_Development_pre,
      na.rm = TRUE
    )
    
  )
  
)



# Order dimensions by magnitude of change

heatmap_data$dimension <- factor(
  
  heatmap_data$dimension,
  
  levels = rev(
    heatmap_data$dimension[
      order(heatmap_data$change,
            decreasing = TRUE)
    ]
  )
  
)



figure3 <- ggplot(
  
  heatmap_data,
  
  aes(
    x = "PHDI change",
    y = dimension,
    fill = change
  )
  
) +
  
  geom_tile(
    height = 0.75
  ) +
  
  geom_text(
    
    aes(
      label = sprintf("%.2f", change)
    ),
    
    size = 6
    
  ) +
  
  scale_fill_gradient(
    
    name = "Mean change",
    
    low = "lightblue",
    
    high = "darkblue"
    
  ) +
  
  labs(
    
    title = "Mean changes in perceived human development dimensions",
    
    subtitle = "Pre-post difference by dimension",
    
    x = NULL,
    
    y = NULL
    
  ) +
  
  theme_classic()



print(figure3)



ggsave(
  
  "Output/Figures/Figure3_PHDI_dimension_heatmap.png",
  
  figure3,
  
  width = 7,
  
  height = 4,
  
  dpi = 300
  
)
############################################################
# END
############################################################