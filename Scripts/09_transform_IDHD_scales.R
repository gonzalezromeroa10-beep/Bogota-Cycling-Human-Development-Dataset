############################################################
# Script: 09_construct_PHDI.R
#
# Construction of the Perceived Human Development Index (PHDI)
#
# Dimensions:
# 1. Psychological Well-being
# 2. Social Capital
# 3. Personal Development
############################################################


library(tidyverse)



############################################################
# 1. Load dataset
############################################################


data <- read_csv(
  "Data/processed/idhd_dataset.csv",
  show_col_types = FALSE
)



############################################################
# 2. Convert survey responses to numeric values
#
# Two response formats exist in the questionnaire:
#
# Emotional scale:
# 1 - Very negative
# 2 - Somewhat negative
# 3 - Neutral
# 4 - Somewhat positive
# 5 - Very positive
#
# Likert scale:
# 1 - Very low/Never
# 2 - Low/Rarely
# 3 - Neutral/Sometimes
# 4 - High/Frequently
# 5 - Very high/Always
############################################################


likert_to_numeric <- function(x){
  
  case_when(
    
    # Emotional scale
    
    str_detect(x, "1 - Muy negativas") ~ 1,
    
    str_detect(x, "2 - Algo negativas") ~ 2,
    
    str_detect(x, "3 - Neutrales") ~ 3,
    
    str_detect(x, "4 - Algo positivas") ~ 4,
    
    str_detect(x, "5 - Muy positivas") ~ 5,
    
    
    # Likert scale
    
    str_detect(x, "Muy baja|Nunca") ~ 1,
    
    str_detect(x, "Baja|Raramente") ~ 2,
    
    str_detect(x, "Neutral|A veces") ~ 3,
    
    str_detect(x, "Alta|Frecuentemente") ~ 4,
    
    str_detect(x, "Muy alta|Siempre") ~ 5,
    
    
    TRUE ~ NA_real_
    
  )
  
}



data_numeric <- data %>%
  
  mutate(
    across(
      everything(),
      likert_to_numeric
    )
  )



############################################################
# 3. Variable mapping
############################################################


# -------------------------------
# Psychological Well-being
# -------------------------------


psychological_pre <- c(
  
  "determine_su_nivel_de_emociones_antes_de_entrar_al_equipo_alegria",
  
  "determine_su_nivel_de_emociones_antes_de_entrar_al_equipo_gratitud",
  
  "determine_su_nivel_de_emociones_antes_de_entrar_al_equipo_tranquilidad",
  
  "determine_su_nivel_de_emociones_antes_de_entrar_al_equipo_relacionamiento_con_otras_personas"
  
)


psychological_post <- c(
  
  "determine_su_nivel_de_emociones_despues_de_entrar_al_equipo_alegria",
  
  "determine_su_nivel_de_emociones_despues_de_entrar_al_equipo_gratitud",
  
  "determine_su_nivel_de_emociones_despues_de_entrar_al_equipo_tranquilidad",
  
  "determine_su_nivel_de_emociones_despues_de_entrar_al_equipo_relacionamiento_con_otras_personas"
  
)



# -------------------------------
# Social Capital
# -------------------------------


social_pre <- c(
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_trabajo_en_equipo",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_comunicacion",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_liderazgo",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_respeto"
  
)



social_post <- c(
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_despues_de_que_ingresara_al_equipo_de_ciclismo_trabajo_en_equipo",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_despues_de_que_ingresara_al_equipo_de_ciclismo_comunicacion",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_despues_de_que_ingresara_al_equipo_de_ciclismo_liderazgo",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_despues_de_que_ingresara_al_equipo_de_ciclismo_respeto"
  
)



# -------------------------------
# Personal Development
# -------------------------------


personal_pre <- c(
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_actitud_y_mentalidad_positiva",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_adaptabilidad",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_desarrollo_personal"
  
)



personal_post <- c(
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_despues_de_que_ingresara_al_equipo_de_ciclismo_actitud_y_mentalidad_positiva",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_despues_de_que_ingresara_al_equipo_de_ciclismo_adaptabilidad",
  
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_despues_de_que_ingresara_al_equipo_de_ciclismo_desarrollo_personal"
  
)



############################################################
# 4. Calculate dimension scores
############################################################


PHDI_data <- data_numeric %>%
  
  mutate(
    
    Psychological_Wellbeing_pre =
      rowMeans(
        across(all_of(psychological_pre)),
        na.rm = TRUE
      ),
    
    Psychological_Wellbeing_post =
      rowMeans(
        across(all_of(psychological_post)),
        na.rm = TRUE
      ),
    
    
    Social_Capital_pre =
      rowMeans(
        across(all_of(social_pre)),
        na.rm = TRUE
      ),
    
    Social_Capital_post =
      rowMeans(
        across(all_of(social_post)),
        na.rm = TRUE
      ),
    
    
    Personal_Development_pre =
      rowMeans(
        across(all_of(personal_pre)),
        na.rm = TRUE
      ),
    
    Personal_Development_post =
      rowMeans(
        across(all_of(personal_post)),
        na.rm = TRUE
      )
    
  )



############################################################
# 5. Calculate PHDI
############################################################


PHDI_data <- PHDI_data %>%
  
  mutate(
    
    PHDI_pre =
      (
        Psychological_Wellbeing_pre +
          Social_Capital_pre +
          Personal_Development_pre
      ) / 3,
    
    
    PHDI_post =
      (
        Psychological_Wellbeing_post +
          Social_Capital_post +
          Personal_Development_post
      ) / 3,
    
    
    Cambio_PHDI =
      PHDI_post - PHDI_pre
    
  )



############################################################
# 6. Save dataset
############################################################


write_csv(
  PHDI_data,
  "Data/processed/PHDI_final.csv"
)



############################################################
# 7. Quality check
############################################################


PHDI_data %>%
  
  select(
    Psychological_Wellbeing_pre,
    Psychological_Wellbeing_post,
    Social_Capital_pre,
    Social_Capital_post,
    Personal_Development_pre,
    Personal_Development_post,
    PHDI_pre,
    PHDI_post,
    Cambio_PHDI
  ) %>%
  
  summary()

############################################################
# 8. Dimension summary
############################################################

dimension_summary <- tibble(
  
  dimension = c(
    "Psychological Well-being",
    "Social Capital",
    "Personal Development"
  ),
  
  pre = c(
    mean(PHDI_data$Psychological_Wellbeing_pre, na.rm = TRUE),
    mean(PHDI_data$Social_Capital_pre, na.rm = TRUE),
    mean(PHDI_data$Personal_Development_pre, na.rm = TRUE)
  ),
  
  post = c(
    mean(PHDI_data$Psychological_Wellbeing_post, na.rm = TRUE),
    mean(PHDI_data$Social_Capital_post, na.rm = TRUE),
    mean(PHDI_data$Personal_Development_post, na.rm = TRUE)
  )
  
)


write_csv(
  dimension_summary,
  "Output/PHDI_dimension_summary.csv"
)


print(dimension_summary)