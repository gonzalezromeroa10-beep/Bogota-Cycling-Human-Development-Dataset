############################################################
# Script: 10_create_IDHD_dimensions.R
#
# Creates the three dimensions of the IDHD.
############################################################

library(tidyverse)


# Load numeric IDHD dataset

idhd_data <- read_csv(
  "Data/processed/idhd_numeric.csv"
)


# Reverse negative emotions
# Higher values represent higher wellbeing

idhd_data <- idhd_data %>%
  mutate(
    across(
      contains("tristeza"),
      ~6 - .
    ),
    across(
      contains("rabia"),
      ~6 - .
    )
  )


# Psychological wellbeing dimension

idhd_data <- idhd_data %>%
  mutate(
    psychological_wellbeing_pre = rowMeans(
      select(
        .,
        contains("antes_de_entrar_al_equipo_alegria"),
        contains("antes_de_entrar_al_equipo_amor"),
        contains("antes_de_entrar_al_equipo_cuidado_y_proteccion"),
        contains("antes_de_entrar_al_equipo_gratitud"),
        contains("antes_de_entrar_al_equipo_relacionamiento"),
        contains("antes_de_entrar_al_equipo_tranquilidad"),
        contains("tristeza"),
        contains("rabia")
      ),
      na.rm = TRUE
    ),
    
    psychological_wellbeing_post = rowMeans(
      select(
        .,
        contains("despues_de_entrar_al_equipo_alegria"),
        contains("despues_de_entrar_al_equipo_amor"),
        contains("despues_de_entrar_al_equipo_cuidado_y_proteccion"),
        contains("despues_de_entrar_al_equipo_gratitud"),
        contains("despues_de_entrar_al_equipo_relacionamiento"),
        contains("despues_de_entrar_al_equipo_tranquilidad")
      ),
      na.rm = TRUE
    )
  )


# Social capital dimension

idhd_data <- idhd_data %>%
  mutate(
    social_capital_pre = rowMeans(
      select(
        .,
        contains("antes_de_que_ingresara_al_equipo_de_ciclismo_trabajo_en_equipo"),
        contains("antes_de_que_ingresara_al_equipo_de_ciclismo_comunicacion"),
        contains("antes_de_que_ingresara_al_equipo_de_ciclismo_liderazgo"),
        contains("antes_de_que_ingresara_al_equipo_de_ciclismo_respeto")
      ),
      na.rm = TRUE
    ),
    
    social_capital_post = rowMeans(
      select(
        .,
        contains("despues_de_que_ingresara_al_equipo_de_ciclismo_trabajo_en_equipo"),
        contains("despues_de_que_ingresara_al_equipo_de_ciclismo_comunicacion"),
        contains("despues_de_que_ingresara_al_equipo_de_ciclismo_liderazgo"),
        contains("despues_de_que_ingresara_al_equipo_de_ciclismo_respeto")
      ),
      na.rm = TRUE
    )
  )


# Personal development dimension

idhd_data <- idhd_data %>%
  mutate(
    personal_development_pre = rowMeans(
      select(
        .,
        contains("antes_de_que_ingresara_al_equipo_de_ciclismo_actitud"),
        contains("antes_de_que_ingresara_al_equipo_de_ciclismo_adaptabilidad"),
        contains("antes_de_que_ingresara_al_equipo_de_ciclismo_desarrollo_personal")
      ),
      na.rm = TRUE
    ),
    
    personal_development_post = rowMeans(
      select(
        .,
        contains("despues_de_que_ingresara_al_equipo_de_ciclismo_actitud"),
        contains("despues_de_que_ingresara_al_equipo_de_ciclismo_adaptabilidad"),
        contains("despues_de_que_ingresara_al_equipo_de_ciclismo_desarrollo_personal")
      ),
      na.rm = TRUE
    )
  )


# Export dimensions dataset

write_csv(
  idhd_data,
  "Data/processed/idhd_dimensions.csv"
)


# Review dimensions

idhd_data %>%
  select(
    psychological_wellbeing_pre,
    psychological_wellbeing_post,
    social_capital_pre,
    social_capital_post,
    personal_development_pre,
    personal_development_post
  ) %>%
  summary()