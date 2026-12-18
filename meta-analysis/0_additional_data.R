library(dplyr)
library(lubridate)
library(ggplot2)
library(slider)

Tundra_Flux_raw <- readRDS(file.path(data_dir, "Tundra_Flux_raw_v1.rds"))
df1 <- read.csv(file.path(data_dir, "df_1.csv"), stringsAsFactors = FALSE)

# site_id is Exp_ID
# plot_id is Plot_ID
# latitude is N_Coord_Plot
# longitude is E_Coord_Plot
# treatment is Treatment
# flux_year is Year
# flux_date is Date
# flux_doy is Julian_Day
# reco is gC_CO2
# air_temperature is Air_Temp
# soil_temperature is Soil_Temp
# soil_moisture is SM
# som_mineral is SOM_Min
# som_organic is SOM_Org
# son_mineral is SON_Min
# son_organic is SON_Org
# soc_mineral is SOC_Min
# soc_organic is SOC_Org
# c_n_mineral is CN_Min
# c_n_organic is CN_Org
# ph_h2o_mineral is pH_Min
# ph_h2o_organic is pH_Org
# bulk_density_mineral is BD_Min
# bulk_density_organic is BD_Org
# organic_layer_depth is OL_D
# biomass is BM
# graminoids_cover is Graminoids
# forbs_cover is Forbs
# deciduous_shrubs_cover is Decid_Shrubs
# evergreen_shrubs_cover is Evergr_Shrubs
# mosses_cover is Mosses
# lichen_cover is Lichens
# total_vascular_plant_cover is Tot_Vascular
# mean_annual_temp is Temp_Annual
# mean_annual_prec is Prec_Annual
# measurement_method is MM
# time_of_measurement is Time
# machine is Machine
# machine_type is Machine_Type

# renaming columns in Tundra_Flux
Tundra_Flux_raw <- Tundra_Flux_raw %>%
  rename(
    Exp_ID = site_id,
    Plot_ID = plot_id,
    N_Coord_Plot = latitude,
    E_Coord_Plot = longitude,
    Treatment = treatment,
    Year = flux_year,
    Date = flux_date,
    Julian_Day = flux_doy,
    gC_CO2 = reco,
    Air_Temp = air_temperature,
    Soil_Temp = soil_temperature,
    SM = soil_moisture,
    SOM_Min = som_mineral,
    SOM_Org = som_organic,
    SON_Min = son_mineral,
    SON_Org = son_organic,
    SOC_Min = soc_mineral,
    SOC_Org = soc_organic,
    CN_Min = c_n_mineral,
    CN_Org = c_n_organic,
    pH_Min = ph_h2o_mineral,
    pH_Org = ph_h2o_organic,
    BD_Min = bulk_density_mineral,
    BD_Org = bulk_density_organic,
    OL_D = organic_layer_depth,
    BM = biomass,
    Graminoids = graminoids_cover,
    Forbs = forbs_cover,
    Decid_Shrubs = deciduous_shrubs_cover,
    Evergr_Shrubs = evergreen_shrubs_cover,
    Mosses = mosses_cover,
    Lichens = lichen_cover,
    Tot_Vascular = total_vascular_plant_cover,
    Temp_Annual = mean_annual_temperature,
    Prec_Annual = mean_annual_precipitation,
    MM = measurement_method,
    Time = time_of_measurement,
    Machine = machine,
    Machine_Type = machine_type
  )

# create a dataset ID {Exp_ID}_ER_{Year}
Tundra_Flux_raw <- Tundra_Flux_raw %>%
  mutate(
    Dataset_ID = paste0(Exp_ID, "_ER_", Year)
  )

# choose values from vegetation period (June to August except for Australia (October to February))
Tundra_Flux_raw <- Tundra_Flux_raw %>%
  mutate(
    Month = lubridate::month(Date)
  ) %>%
  filter(
    (Exp_ID == "AUS_1" & Month %in% c(10, 11, 12, 1, 2)) |
      (Exp_ID != "AUS_1" & Month %in% c(6, 7, 8))
  ) %>%
  dplyr::select(-Month)

# calculate daily values 
df1 <- df1 %>%
  mutate(
    Date = as.Date(Date, format = "%d/%m/%Y"),
    Exp_ID = as.character(Exp_ID),
    Plot_ID = as.character(Plot_ID),
    Treatment = as.character(Treatment)
  )

Tundra_Flux_raw <- Tundra_Flux_raw %>%
  mutate(
    Exp_ID = as.character(Exp_ID),
    Plot_ID = as.character(Plot_ID),
    Treatment = as.character(Treatment)
  )

group_vars <- c(
  "Dataset_ID",
  "Exp_ID",
  "Plot_ID",
  "Treatment",
  "Date",
  "Year"
)

df1_mean_vars <- c(
  "CO2", "gC_CO2",
  "Air_Temp", "Soil_Temp",
  "Soil_Temp_2cm_add", "Soil_Temp_5cm_add",
  "Soil_Temp_10cm_add", "Soil_Temp_20cm_add",
  "Soil_Temp_30cm_add", "Soil_Temp_40cm_add",
  "SM", "SM_30cm_add", "WTD", "Thaw_D", "SM_Plot",
  
  "SOM_Min", "SOM_Org",
  "SON_Min", "SON_Org",
  "SOC_Min", "SOC_Org",
  "CN_Min", "CN_Org",
  "pH_Min", "pH_Org",
  "BD_Min", "BD_Org", "OL_D",
  
  "Mean_H", "BM",
  "Graminoids", "Forbs",
  "Decid_Shrubs", "Evergr_Shrubs",
  "Mosses", "Lichens",
  "Tot_Vascular", "Tot_Shrubs"
)

df1_daily <- df1 %>%
  group_by(across(all_of(group_vars))) %>%
  summarise(
    across(
      all_of(df1_mean_vars),
      ~ mean(.x, na.rm = TRUE)
    ),
    .groups = "drop"
  )

flux_mean_vars <- c(
  "gC_CO2", "par",
  "Air_Temp", "Soil_Temp",
  "SM", "water_table",
  "thaw_depth", "chamber_temperature",
  
  "Tot_Vascular", "Decid_Shrubs",
  "Evergr_Shrubs", "Forbs",
  "Graminoids", "Lichens", "Mosses",
  "plant_height", "BM",
  
  "OL_D", "BD_Org", "BD_Min",
  "CN_Org", "CN_Min",
  "SOC_Org", "SOC_Min",
  "SON_Org", "SON_Min",
  "SOM_Org", "SOM_Min",
  "pH_Org", "pH_Min"
)

Tundra_Flux_daily <- Tundra_Flux_raw %>%
  group_by(across(all_of(group_vars))) %>%
  summarise(
    across(
      all_of(flux_mean_vars),
      ~ mean(.x, na.rm = TRUE)
    ),
    vegetation_type = first(vegetation_type),
    veg_survey_year = first(veg_survey_year),
    soil_survey_year = first(soil_survey_year),
    .groups = "drop"
  )

# make NaN to NA
df1_daily <- df1_daily %>%
  mutate(across(where(is.numeric), ~ replace(.x, is.nan(.x), NA_real_)))

Tundra_Flux_daily <- Tundra_Flux_daily %>%
  mutate(across(where(is.numeric), ~ replace(.x, is.nan(.x), NA_real_)))

# merge datasets, Tundra_Flux gets the variable name with _new
df1_new <- df1_daily %>%
  full_join(
    Tundra_Flux_daily,
    by = group_vars,
    suffix = c("", "_new"),
    relationship = "one-to-one"
  )

# compare the amount data 
nrow(df1_daily)           # 12864
nrow(Tundra_Flux_daily)   # 17586

nrow(df1_new)             # 18465, so data original data is extended by about 50%

# testing if the Tundraflux database data matches with our original data from the paper
cols <- names(df1_new)

common_vars <- cols[
  !grepl("_new$", cols) &
    paste0(cols, "_new") %in% cols
]

difference_data <- data.frame(
  lapply(common_vars, function(var) {
    df1_new[[var]] - df1_new[[paste0(var, "_new")]]
  })
)

names(difference_data) <- common_vars

difference_long <- difference_data %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Difference"
  ) %>%
  filter(!is.na(Difference))

ggplot(difference_long, aes(x = Difference)) +
  geom_histogram(
    bins = 30,
    fill = "steelblue",
    color = "white"
  ) +
  geom_vline(
    xintercept = 0,
    color = "red",
    linetype = "dashed"
  ) +
  facet_wrap(~ Variable, scales = "free", ncol = 3) +
  labs(
    title = "Differences between df1 and Tundra_Flux",
    x = "Difference (df1 - Tundra_Flux)",
    y = "Frequency"
  ) +
  theme_minimal()

# SOC and SON seem to have big deviations, let's check again

differences <- data.frame(
  Variable = common_vars,
  Mean_Absolute_Difference = sapply(common_vars, function(var) {
    mean(
      abs(df1_new[[var]] - df1_new[[paste0(var, "_new")]]),
      na.rm = TRUE
    )
  })
)

differences
# SOC and SON have suspiciously big differences

# After talking to Carsten, we go with the _new data (the data from the Tundraflux
# database) instead of the data from the Maes et al. paper

# The workflow from above gets a little upgraded.
# Changes:
# 1. the numbers of observations per day per treatment per site get calculated
# 2. the final dataset gets only one column per variable for which the Tundra_Flux
#    data is preferred if both data sources have the data for one day (in other
#    words: Tundra_Flux_daily is filled with df1_daily)


# Prepare raw datasets
df1 <- df1 %>%
  mutate(
    Date = as.Date(Date, format = "%d/%m/%Y"),
    Exp_ID = as.character(Exp_ID),
    Plot_ID = as.character(Plot_ID),
    Treatment = as.character(Treatment)
  )

Tundra_Flux_raw <- Tundra_Flux_raw %>%
  mutate(
    Date = as.Date(Date),
    Exp_ID = as.character(Exp_ID),
    Plot_ID = as.character(Plot_ID),
    Treatment = as.character(Treatment)
  )

# grouping variables
daily_group_vars <- c(
  "Dataset_ID",
  "Exp_ID",
  "Year",
  "Treatment",
  "Date"
)

# Variables to calculate for df1
df1_mean_vars <- c(
  "CO2", "gC_CO2",
  "Air_Temp", "Soil_Temp",
  "Soil_Temp_2cm_add", "Soil_Temp_5cm_add",
  "Soil_Temp_10cm_add", "Soil_Temp_20cm_add",
  "Soil_Temp_30cm_add", "Soil_Temp_40cm_add",
  "SM", "SM_30cm_add", "WTD", "Thaw_D", "SM_Plot",
  
  "SOM_Min", "SOM_Org",
  "SON_Min", "SON_Org",
  "SOC_Min", "SOC_Org",
  "CN_Min", "CN_Org",
  "pH_Min", "pH_Org",
  "BD_Min", "BD_Org", "OL_D",
  
  "Mean_H", "BM",
  "Graminoids", "Forbs",
  "Decid_Shrubs", "Evergr_Shrubs",
  "Mosses", "Lichens",
  "Tot_Vascular", "Tot_Shrubs"
)

# Daily means df1
df1_daily_means <- df1 %>%
  group_by(across(all_of(daily_group_vars))) %>%
  summarise(
    across(
      all_of(df1_mean_vars),
      ~ mean(.x, na.rm = TRUE)
    ),
    .groups = "drop"
  )

# number of observations df1
df1_daily_counts <- df1 %>%
  group_by(across(all_of(daily_group_vars))) %>%
  summarise(
    across(
      all_of(df1_mean_vars),
      ~ sum(!is.na(.x)),
      .names = "n_{.col}"
    ),
    .groups = "drop"
  )

# join daily values and number of observations df1
df1_daily <- df1_daily_means %>%
  left_join(
    df1_daily_counts,
    by = daily_group_vars,
    relationship = "one-to-one"
  )


# Variables to calculate for Tundra_Flux_raw
flux_mean_vars <- c(
  "gC_CO2", "par",
  "Air_Temp", "Soil_Temp",
  "SM", "water_table",
  "thaw_depth", "chamber_temperature",
  
  "Tot_Vascular", "Decid_Shrubs",
  "Evergr_Shrubs", "Forbs",
  "Graminoids", "Lichens", "Mosses",
  "plant_height", "BM",
  
  "OL_D", "BD_Org", "BD_Min",
  "CN_Org", "CN_Min",
  "SOC_Org", "SOC_Min",
  "SON_Org", "SON_Min",
  "SOM_Org", "SOM_Min",
  "pH_Org", "pH_Min"
)


# Daily means TF, keeping vegetation type and survey years of vegetation and soil
Tundra_Flux_daily_means <- Tundra_Flux_raw %>%
  group_by(across(all_of(daily_group_vars))) %>%
  summarise(
    across(
      all_of(flux_mean_vars),
      ~ mean(.x, na.rm = TRUE)
    ),
    vegetation_type = first(vegetation_type),
    veg_survey_year = first(veg_survey_year),
    soil_survey_year = first(soil_survey_year),
    .groups = "drop"
  )

# number of observations TF
Tundra_Flux_daily_counts <- Tundra_Flux_raw %>%
  group_by(across(all_of(daily_group_vars))) %>%
  summarise(
    across(
      all_of(flux_mean_vars),
      ~ sum(!is.na(.x)),
      .names = "n_{.col}"
    ),
    .groups = "drop"
  )

# join daily values and number of observations TF
Tundra_Flux_daily <- Tundra_Flux_daily_means %>%
  left_join(
    Tundra_Flux_daily_counts,
    by = daily_group_vars,
    relationship = "one-to-one"
  )


# Replace NaN with NA
df1_daily <- df1_daily %>%
  mutate(
    across(
      where(is.numeric),
      ~ replace(.x, is.nan(.x), NA_real_)
    )
  )

Tundra_Flux_daily <- Tundra_Flux_daily %>%
  mutate(
    across(
      where(is.numeric),
      ~ replace(.x, is.nan(.x), NA_real_)
    )
  )


# Merge daily datasets of df1 and TF
df1_new <- df1_daily %>%
  full_join(
    Tundra_Flux_daily,
    by = daily_group_vars,
    suffix = c("", "_new"),
    relationship = "one-to-one"
  )


# preferring TF values, fill with df1
common_vars <- names(df1_new)[
  !grepl("_new$", names(df1_new)) &
    paste0(names(df1_new), "_new") %in% names(df1_new)
]


# detecting if filled df1 values are outliers compared to TF and set them NA
# this might have happened since SOC and SON have a decimal point shift in the data sources

df1_final <- df1_new %>%
  group_by(
    across(all_of(setdiff(daily_group_vars, "Date")))
  ) %>%
  arrange(Date, .by_group = TRUE)

df1_outliers <- data.frame()


for (var in common_vars) {
  
  new_var <- paste0(var, "_new")
  
  # Only check measurement variables, not observation counts
  if (!grepl("^n_", var)) {
    
    df1_final <- df1_final %>%
      mutate(
        
        # Moving mean based exclusively on Tundra_Flux
        .local_mean = slider::slide_index_dbl(
          .data[[new_var]],
          .i = Date,
          .f = ~ if (all(is.na(.x))) {
            NA_real_
          } else {
            mean(.x, na.rm = TRUE)
          },
          .before = 5,
          .after = 5
        ),
        
        # Moving standard deviation based exclusively on TF
        .local_sd = slider::slide_index_dbl(
          .data[[new_var]],
          .i = Date,
          .f = ~ if (sum(!is.na(.x)) < 2) {
            NA_real_
          } else {
            sd(.x, na.rm = TRUE)
          },
          .before = 5,
          .after = 5
        ),
        
        # Identify outliers from df1
        .outlier = is.na(.data[[new_var]]) &
          !is.na(.data[[var]]) &
          !is.na(.local_sd) &
          abs(.data[[var]] - .local_mean) > 3 * .local_sd,
        
        # Remove outliers from df1
        !!rlang::sym(var) := if_else(
          .outlier,
          NA_real_,
          .data[[var]]
        )
      )
    
    # Save rejected values
    rejected <- df1_final %>%
      ungroup() %>%
      filter(.outlier) %>%
      transmute(
        across(all_of(daily_group_vars)),
        Variable = var,
        df1_value = .data[[var]],
        TF_moving_mean = .local_mean,
        TF_moving_sd = .local_sd,
        Deviation_SD = abs(.data[[var]] - .local_mean) / .local_sd
      )
    
    df1_outliers <- bind_rows(
      df1_outliers,
      rejected
    )
    
    # Remove temporary columns
    df1_final <- df1_final %>%
      dplyr::select(-.local_mean, -.local_sd, -.outlier)
  }
}

df1_final <- df1_final %>%
  ungroup()



# Calculate data source for each variable
data_source_summary <- bind_rows(
  
  lapply(common_vars, function(var) {
    
    new_var <- paste0(var, "_new")
    
    tibble(
      Dataset_ID = df1_final$Dataset_ID,
      Variable = var,
      Source = case_when(
        !is.na(df1_final[[new_var]]) ~ "Tundra_Flux",
        is.na(df1_final[[new_var]]) & !is.na(df1_final[[var]]) ~ "df1",
        TRUE ~ NA_character_
      )
    )
  })
  
) %>%
  filter(!is.na(Source)) %>%
  count(Dataset_ID, Variable, Source, name = "n") %>%
  group_by(Dataset_ID, Variable) %>%
  mutate(
    Total = sum(n),
    Percentage = n / Total * 100
  ) %>%
  ungroup()

overall_source_summary <- data_source_summary %>%
  group_by(Source) %>%
  summarise(
    n = sum(n),
    Percentage = n / sum(data_source_summary$n) * 100,
    .groups = "drop"
  )

dataset_source_summary <- data_source_summary %>%
  group_by(Dataset_ID, Source) %>%
  summarise(
    n = sum(n),
    .groups = "drop"
  ) %>%
  group_by(Dataset_ID) %>%
  mutate(
    Total = sum(n),
    Percentage = n / Total * 100
  ) %>%
  ungroup()


for (var in common_vars) {
  
  new_var <- paste0(var, "_new")
  
  # keep 0 if necessary
  if (grepl("^n_", var)) {
    df1_final[[var]] <- dplyr::coalesce(
      dplyr::na_if(df1_final[[new_var]], 0),
      df1_final[[var]]
    )
  } else {
    df1_final[[var]] <- dplyr::coalesce(
      df1_final[[new_var]],
      df1_final[[var]]
    )
  }
  
  df1_final[[new_var]] <- NULL
}


# final checks
# Check whether _new columns remain
names(df1_final)[grepl("_new$", names(df1_final))] # should be 0

# Check number of daily records per treatment
df1_final %>%
  count(Treatment)          # 2068 CTL and 1755 OTC (ignoring the different amount
                            # of observations per day)

# View final dataset
View(df1_final)


# save data
write.csv(df1_final, file.path(output_data_dir, "df1_final.csv"), row.names = FALSE)


# to keep in mind: the daily values are based on different number of observations
hist(df1_final$n_gC_CO2,
     breaks = max(df1_final$n_gC_CO2),
     freq = FALSE,
     xlab = "number of CO2 measurements per day")

ggplot(df1_final, aes(x = reorder(Exp_ID, n_gC_CO2, FUN = median),
                      y = n_gC_CO2)) +
  geom_boxplot(fill = "cornflowerblue") +
  coord_flip() +
  labs(
    x = "Experiment",
    y = "Number of CO2 measurements per day",
    title = "Daily CO2 measurement counts by experiment"
  ) +
  theme_bw()
