############################################################
# Script: 10_extended_PHDI_analysis.R
#
# Extended psychometric, behavioral, economic, and
# conversion-factor analysis for the Bogota Cycling &
# Human Development Dataset (PHDI).
#
# Outputs:
# - Output/Statistics/PHDI_reliability_alpha.csv
# - Output/Statistics/PHDI_habits_pre_post.csv
# - Output/Statistics/PHDI_training_economic_pre_post.csv
# - Output/Statistics/PHDI_heterogeneity_conversion_factors.csv
# - Output/Manuscript_Tables/Table5_habits_and_resources.csv
# - Output/Manuscript_Tables/Table6_conversion_factors_PHDI.csv
############################################################

library(tidyverse)
library(janitor)
library(psych)

dir.create("Output/Statistics", recursive = TRUE, showWarnings = FALSE)
dir.create("Output/Manuscript_Tables", recursive = TRUE, showWarnings = FALSE)

############################################################
# 1. Load raw survey and PHDI datasets
############################################################

raw_data <- read_csv(
  "Data/raw/encuesta_original.csv",
  show_col_types = FALSE
) %>%
  clean_names() %>%
  mutate(participant_id = row_number())

phdi_data <- read_csv(
  "Data/processed/PHDI_final.csv",
  show_col_types = FALSE
) %>%
  mutate(participant_id = row_number())

# Combine and exclude incomplete respondent (row 25: 47/106 answered, no PHDI)
analysis_data <- raw_data %>%
  left_join(
    phdi_data %>%
      select(
        participant_id,
        Psychological_Wellbeing_pre, Psychological_Wellbeing_post,
        Social_Capital_pre, Social_Capital_post,
        Personal_Development_pre, Personal_Development_post,
        PHDI_pre, PHDI_post, Cambio_PHDI
      ),
    by = "participant_id"
  ) %>%
  filter(!is.na(PHDI_post))

cat("Valid analytic sample (n):", nrow(analysis_data), "\n")

############################################################
# 2. Internal consistency (Cronbach's alpha) of PHDI
############################################################

psych_pre_items <- c(
  "determine_su_nivel_de_emociones_antes_de_entrar_al_equipo_alegria",
  "determine_su_nivel_de_emociones_antes_de_entrar_al_equipo_gratitud",
  "determine_su_nivel_de_emociones_antes_de_entrar_al_equipo_tranquilidad",
  "determine_su_nivel_de_emociones_antes_de_entrar_al_equipo_relacionamiento_con_otras_personas"
)
psych_post_items <- str_replace(psych_pre_items, "_antes_", "_despues_")

social_pre_items <- c(
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_trabajo_en_equipo",
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_comunicacion",
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_liderazgo",
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_respeto"
)
social_post_items <- str_replace(social_pre_items, "_antes_", "_despues_")

personal_pre_items <- c(
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_actitud_y_mentalidad_positiva",
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_adaptabilidad",
  "marque_del_1_al_5_en_cada_uno_de_los_siguientes_aspectos_indicando_su_percepcion_antes_de_que_ingresara_al_equipo_de_ciclismo_desarrollo_personal"
)
personal_post_items <- str_replace(personal_pre_items, "_antes_", "_despues_")

phdi_numeric_items <- phdi_data %>%
  filter(!is.na(PHDI_post))

calc_alpha <- function(df, cols, label, timepoint) {
  sub <- df %>% select(all_of(cols)) %>% drop_na()
  a <- suppressWarnings(psych::alpha(sub, check.keys = FALSE))
  tibble(
    dimension = label,
    time = timepoint,
    n_complete = nrow(sub),
    n_items = ncol(sub),
    cronbach_alpha = round(a$total$raw_alpha, 3),
    std_alpha = round(a$total$std.alpha, 3)
  )
}

reliability_table <- bind_rows(
  calc_alpha(phdi_numeric_items, psych_pre_items, "Psychological Well-being", "Pre"),
  calc_alpha(phdi_numeric_items, psych_post_items, "Psychological Well-being", "Post"),
  calc_alpha(phdi_numeric_items, social_pre_items, "Social Capital", "Pre"),
  calc_alpha(phdi_numeric_items, social_post_items, "Social Capital", "Post"),
  calc_alpha(phdi_numeric_items, personal_pre_items, "Personal Development", "Pre"),
  calc_alpha(phdi_numeric_items, personal_post_items, "Personal Development", "Post"),
  calc_alpha(phdi_numeric_items, c(psych_pre_items, social_pre_items, personal_pre_items), "Global PHDI", "Pre"),
  calc_alpha(phdi_numeric_items, c(psych_post_items, social_post_items, personal_post_items), "Global PHDI", "Post")
)

print(reliability_table)
write_csv(reliability_table, "Output/Statistics/PHDI_reliability_alpha.csv")

############################################################
# 3. Direct 1-5 behavioral & relational items (Cols 34-41)
############################################################

paired_stats <- function(pre, post, label) {
  df <- tibble(pre = as.numeric(pre), post = as.numeric(post)) %>%
    drop_na() %>%
    mutate(diff = post - pre)
  t_res <- t.test(df$post, df$pre, paired = TRUE)
  w_res <- suppressWarnings(wilcox.test(df$post, df$pre, paired = TRUE))
  d_val <- mean(df$diff) / sd(df$diff)
  tibble(
    indicator = label,
    n = nrow(df),
    mean_pre = mean(df$pre),
    sd_pre = sd(df$pre),
    mean_post = mean(df$post),
    sd_post = sd(df$post),
    mean_change = mean(df$diff),
    t_value = unname(t_res$statistic),
    t_p_value = t_res$p.value,
    wilcoxon_V = unname(w_res$statistic),
    wilcoxon_p = w_res$p.value,
    cohens_d = d_val
  )
}

habits_results <- bind_rows(
  paired_stats(
    analysis_data$determine_de_1_a_5_el_nivel_de_los_siguientes_habitos_antes_y_despues_de_pertenecer_al_equipo_donde_1_significa_muy_pobres_y_5_excelentes_habitos_alimenticios_antes,
    analysis_data$determine_de_1_a_5_el_nivel_de_los_siguientes_habitos_antes_y_despues_de_pertenecer_al_equipo_donde_1_significa_muy_pobres_y_5_excelentes_habitos_alimenticios_despues,
    "Eating habits (1-5)"
  ),
  paired_stats(
    analysis_data$determine_de_1_a_5_el_nivel_de_los_siguientes_habitos_antes_y_despues_de_pertenecer_al_equipo_donde_1_significa_muy_pobres_y_5_excelentes_habitos_de_entrenamiento_antes,
    analysis_data$determine_de_1_a_5_el_nivel_de_los_siguientes_habitos_antes_y_despues_de_pertenecer_al_equipo_donde_1_significa_muy_pobres_y_5_excelentes_habitos_de_entrenamiento_despues,
    "Training habits (1-5)"
  ),
  paired_stats(
    analysis_data$determine_de_1_a_5_el_nivel_de_los_siguientes_habitos_antes_y_despues_de_pertenecer_al_equipo_donde_1_significa_muy_pobres_y_5_excelentes_relaciones_familiares_antes,
    analysis_data$determine_de_1_a_5_el_nivel_de_los_siguientes_habitos_antes_y_despues_de_pertenecer_al_equipo_donde_1_significa_muy_pobres_y_5_excelentes_relaciones_familiares_despues,
    "Family relations (1-5)"
  ),
  paired_stats(
    analysis_data$determine_de_1_a_5_el_nivel_de_los_siguientes_habitos_antes_y_despues_de_pertenecer_al_equipo_donde_1_significa_muy_pobres_y_5_excelentes_relaciones_amistad_antes,
    analysis_data$determine_de_1_a_5_el_nivel_de_los_siguientes_habitos_antes_y_despues_de_pertenecer_al_equipo_donde_1_significa_muy_pobres_y_5_excelentes_relaciones_amistad_despues,
    "Friendship relations (1-5)"
  )
)

print(habits_results)
write_csv(habits_results, "Output/Statistics/PHDI_habits_pre_post.csv")

############################################################
# 4. Training hours & economic burden pre-post (Cols 15-18)
############################################################

hours_to_midpoint <- function(x) {
  case_when(
    str_detect(x, "No le dedicaba") ~ 0,
    str_detect(x, "0-3") ~ 1.5,
    str_detect(x, "4 - 6") ~ 5.0,
    str_detect(x, "7 - 9") ~ 8.0,
    str_detect(x, "Mas de 10") ~ 12.0,
    str_detect(x, "10- 12") ~ 11.0,
    str_detect(x, "13-15") ~ 14.0,
    str_detect(x, "Mas de 15") ~ 16.5,
    TRUE ~ NA_real_
  )
}

pct_to_midpoint <- function(x) {
  case_when(
    str_detect(x, "No había gasto") ~ 0,
    str_detect(x, "5 - 10%") ~ 7.5,
    str_detect(x, "11 - 25%") ~ 18.0,
    str_detect(x, "26 - 41") ~ 33.5,
    str_detect(x, "50 %") ~ 50.0,
    str_detect(x, "51 - 65%") ~ 58.0,
    str_detect(x, "Mas del 70%") ~ 75.0,
    TRUE ~ NA_real_
  )
}

analysis_data <- analysis_data %>%
  mutate(
    hours_pre = hours_to_midpoint(cuanto_tiempo_le_dedicabas_a_los_entrenamientos_en_la_semana_antes_de_entrar_al_equipo),
    hours_post = hours_to_midpoint(ahora_cuanto_tiempo_le_dedicas_a_los_entrenamientos_en_la_semana),
    income_pct_pre = pct_to_midpoint(que_porcentaje_de_tu_ingreso_se_iba_para_el_ciclismo_antes_de_entrar_al_equipo),
    income_pct_post = pct_to_midpoint(que_porcentaje_de_sus_ingresos_o_apoyo_familiar_se_va_para_el_ciclismo)
  )

resource_results <- bind_rows(
  paired_stats(analysis_data$hours_pre, analysis_data$hours_post, "Weekly training hours (est. midpoint)"),
  paired_stats(analysis_data$income_pct_pre, analysis_data$income_pct_post, "Income/family support spent on cycling (%)")
)

print(resource_results)
write_csv(resource_results, "Output/Statistics/PHDI_training_economic_pre_post.csv")

table5 <- bind_rows(habits_results, resource_results) %>%
  mutate(
    Pre = sprintf("%.2f (%.2f)", mean_pre, sd_pre),
    Post = sprintf("%.2f (%.2f)", mean_post, sd_post),
    Change = round(mean_change, 2),
    Cohens_d = round(cohens_d, 2),
    p_value = signif(wilcoxon_p, 3)
  ) %>%
  select(indicator, n, Pre, Post, Change, Cohens_d, p_value)

write_csv(table5, "Output/Manuscript_Tables/Table5_habits_and_resources.csv")

############################################################
# 5. Conversion factors & heterogeneity of Cambio_PHDI
############################################################

analysis_data <- analysis_data %>%
  mutate(
    income_group = case_when(
      cual_es_el_nivel_de_ingreso_de_tu_familia %in% c(
        "0 - 200 mil al mes", "650 mil a 850 mil", "950 mil 1 millon",
        "1 millon 500 a 2 millones", "2 millones 1 a 2 millones 500"
      ) ~ "Lower/Middle (<= 2.5M COP)",
      TRUE ~ "Higher (> 2.5M COP)"
    ),
    safety_group = case_when(
      str_detect(como_te_sientes_al_desplazarte_en_bicicleta_hacia_los_entrenamientos_o_carreras_califica_tu_nivel_de_seguridad_percibida_en_la_siguiente_escala, "^1 -|^2 -") ~ "Safe / Very safe",
      TRUE ~ "Moderate / Insecure"
    ),
    tenure_group = case_when(
      hace_cuanto_tiempo_practicas_ciclismo_de_manera_profesional_es_decir_con_entrenamientos_sistematizados %in% c(
        "0 - 3 meses", "7 - 9 meses", "10 - 12 meses"
      ) ~ "<= 1 year",
      TRUE ~ "> 1 year"
    ),
    gov_support = case_when(
      str_detect(
        tolower(coalesce(soy_beneficiario_a_o_estoy_inscrito_a_en_algun_programa_deportivo_del_idrd_la_alcaldia_o_algun_programa_del_gobierno_si_la_respuesta_es_si_cual_programa, "")),
        "liga|talento|taleno|selecci|beneficiario"
      ) ~ "Yes",
      TRUE ~ "No"
    )
  )

group_comparison <- function(df, group_var, factor_name) {
  sub <- df %>%
    select(group = all_of(group_var), PHDI_pre, PHDI_post, Cambio_PHDI) %>%
    filter(!is.na(Cambio_PHDI))
  w_res <- suppressWarnings(wilcox.test(Cambio_PHDI ~ group, data = sub))
  sub %>%
    group_by(group) %>%
    summarise(
      factor = factor_name,
      n = n(),
      mean_pre = round(mean(PHDI_pre), 2),
      mean_post = round(mean(PHDI_post), 2),
      mean_change = round(mean(Cambio_PHDI), 2),
      sd_change = round(sd(Cambio_PHDI), 2),
      wilcoxon_p = round(w_res$p.value, 4),
      .groups = "drop"
    ) %>%
    select(factor, group, everything())
}

heterogeneity_table <- bind_rows(
  group_comparison(analysis_data, "sexo", "Sex"),
  group_comparison(analysis_data, "income_group", "Family income"),
  group_comparison(analysis_data, "safety_group", "Perceived road safety"),
  group_comparison(analysis_data, "tenure_group", "Cycling tenure"),
  group_comparison(analysis_data, "gov_support", "Public sport program")
)

print(heterogeneity_table)
write_csv(heterogeneity_table, "Output/Statistics/PHDI_heterogeneity_conversion_factors.csv")
write_csv(heterogeneity_table, "Output/Manuscript_Tables/Table6_conversion_factors_PHDI.csv")

cat("\nExtended PHDI analysis completed successfully.\n")
