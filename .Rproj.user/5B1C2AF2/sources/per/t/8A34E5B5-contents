############################################################
# Script: 05_update_dictionary.R
#
# Updates variable classification in the data dictionary.
############################################################

library(tidyverse)


# Load dictionary template
dictionary <- read_csv(
  "Documentation/data_dictionary.csv"
)


# Classify variables by conceptual dimension
dictionary <- dictionary %>%
  mutate(
    dimension = case_when(
      
      # Demographic variables
      str_detect(
        variable_name,
        "edad|sexo|ciudad_de_origen|nivel_de_estudios"
      ) ~ "Demographic characteristics",
      
      # Socioeconomic variables
      str_detect(
        variable_name,
        "servicios|vive_en|donde_vive|ingreso|labora|actividad_realizas"
      ) ~ "Socioeconomic context",
      
      # Sport participation variables
      str_detect(
        variable_name,
        "ciclismo|entrenamientos|porcentaje.*ingreso"
      ) ~ "Sport participation",
      
      TRUE ~ dimension
    )
  )


# Assign analytical role
dictionary <- dictionary %>%
  mutate(
    role = case_when(
      
      variable_name == "marca_temporal" ~ "Excluded",
      
      dimension %in% c(
        "Demographic characteristics",
        "Socioeconomic context"
      ) ~ "Descriptive",
      
      dimension == "Sport participation" ~ "Explanatory",
      
      TRUE ~ role
    )
  )


# Assign inclusion in IDHD
dictionary <- dictionary %>%
  mutate(
    include_IDHD = case_when(
      
      dimension == "Sport participation" ~ "NO",
      
      role == "Descriptive" ~ "NO",
      
      TRUE ~ include_IDHD
    )
  )


# Export updated dictionary
write_csv(
  dictionary,
  "Documentation/data_dictionary_v2.csv"
)


# Check classification
dictionary %>%
  select(
    variable_name,
    dimension,
    role,
    include_IDHD
  ) %>%
  head(25)