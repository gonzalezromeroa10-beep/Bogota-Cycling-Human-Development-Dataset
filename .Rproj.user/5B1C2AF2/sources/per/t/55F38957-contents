############################################################
# Script: 06_refine_dictionary.R
#
# Refines conceptual classification of survey variables.
############################################################

library(tidyverse)


# Load classified dictionary
dictionary <- read_csv(
  "Documentation/data_dictionary_v2.csv"
)


# Refine dimensions and analytical roles
dictionary <- dictionary %>%
  mutate(
    
    dimension = case_when(
      
      # Psychological wellbeing variables
      str_detect(
        variable_name,
        "alegria|amor|gratitud|tranquilidad|tristeza|rabia|cuidado_y_proteccion|relacionamiento"
      ) ~ "Psychological wellbeing",
      
      # Social capital and personal development variables
      str_detect(
        variable_name,
        "actitud|trabajo_en_equipo|comunicacion|liderazgo|adaptabilidad|respeto|desarrollo_personal"
      ) ~ "Personal development and social capital",
      
      # Safety and discrimination variables
      str_detect(
        variable_name,
        "seguridad|agredido|discriminad|desplazarte|recorrido"
      ) ~ "Safety and social context",
      
      # Sport motivation variables
      str_detect(
        variable_name,
        "motivo|motivo_a_unirse|motivo_iniciar"
      ) ~ "Sport motivation",
      
      # Life perception and capabilities
      str_detect(
        variable_name,
        "vida_en_general|proyecto_de_vida|libre_de_decidir|libre_de_ejercer|imaginacion|expresarse"
      ) ~ "Capabilities and life perception",
      
      TRUE ~ dimension
    ),
    
    
    role = case_when(
      
      # Variables included in IDHD
      str_detect(
        variable_name,
        "alegria|amor|gratitud|tranquilidad|cuidado_y_proteccion|relacionamiento|actitud|trabajo_en_equipo|comunicacion|liderazgo|adaptabilidad|respeto|desarrollo_personal"
      ) ~ "IDHD component",
      
      # Context variables
      TRUE ~ role
    ),
    
    
    include_IDHD = case_when(
      
      role == "IDHD component" ~ "YES",
      
      TRUE ~ include_IDHD
    )
  )


# Export refined dictionary
write_csv(
  dictionary,
  "Documentation/data_dictionary_v3.csv"
)


# Check final classification
dictionary %>%
  select(
    variable_name,
    dimension,
    role,
    include_IDHD
  ) %>%
  filter(
    role == "IDHD component"
  )