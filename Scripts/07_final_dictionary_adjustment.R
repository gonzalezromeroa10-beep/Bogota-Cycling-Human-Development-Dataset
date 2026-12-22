############################################################
# Script: 07_final_dictionary_adjustment.R
#
# Final conceptual adjustments to the data dictionary.
############################################################

library(tidyverse)


# Load refined dictionary
dictionary <- read_csv(
  "Documentation/data_dictionary_v3.csv"
)


# Adjust conceptual dimensions and IDHD variables
dictionary <- dictionary %>%
  mutate(
    
    dimension = case_when(
      
      # Social capital
      str_detect(
        variable_name,
        "trabajo_en_equipo|comunicacion|liderazgo|respeto"
      ) ~ "Social capital",
      
      # Personal development
      str_detect(
        variable_name,
        "actitud_y_mentalidad_positiva|adaptabilidad|desarrollo_personal"
      ) ~ "Personal development",
      
      # Psychological wellbeing
      str_detect(
        variable_name,
        "alegria|amor|gratitud|tranquilidad|cuidado_y_proteccion|relacionamiento|tristeza|rabia"
      ) ~ "Psychological wellbeing",
      
      # Capabilities
      str_detect(
        variable_name,
        "vida_en_general|proyecto_de_vida|libre_de_decidir|libre_de_ejercer|imaginacion|expresarse"
      ) ~ "Capabilities and life perception",
      
      TRUE ~ dimension
    ),
    
    
    role = case_when(
      
      str_detect(
        variable_name,
        "alegria|amor|gratitud|tranquilidad|cuidado_y_proteccion|relacionamiento|trabajo_en_equipo|comunicacion|liderazgo|respeto|actitud_y_mentalidad_positiva|adaptabilidad|desarrollo_personal"
      ) ~ "IDHD component",
      
      TRUE ~ role
    ),
    
    
    include_IDHD = case_when(
      
      role == "IDHD component" ~ "YES",
      
      TRUE ~ include_IDHD
    )
  )


# Export final dictionary
write_csv(
  dictionary,
  "Documentation/data_dictionary_final.csv"
)


# Review IDHD variables
dictionary %>%
  filter(include_IDHD == "YES") %>%
  select(
    variable_name,
    dimension,
    role
  )