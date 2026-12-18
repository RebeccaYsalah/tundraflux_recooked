library(dplyr)
library(lubridate)
library(ggplot2)

# #CHANGES: Experiment "daily_values/without_outliers" - Tundra Flux database (TF) only, DAILY values.
# #CHANGES: Aim: replicate Maes et al. (2024, Nature 629:105-113, Methods) as closely as possible:
# #CHANGES:   ALA_1 night-time values with PAR < 5 -> plot-level daily means -> growing season ->
# #CHANGES:   (without_outliers only) daily ER outside mean +/- 3 SD within a dataset removed.
# #CHANGES: Input is Tundra_Flux_raw_v1.rds. Not used: df_1.csv (Maes), Tundra_Flux_daily_v1.rds, TF outlier_flag.
# #CHANGES: All decisions and justifications: CHANGES.md.

# #CHANGES: paths point to this experiment folder (found with here() from the repo root).
library(here)  # CHANGES: portable paths for GitHub
source(here("config.R"))  # CHANGES: as in tundraflux_recooked (copy config_template.R to config.R)
exp_dir <- here("daily_values", "without_outliers")  # CHANGES: relative to repo root, replaces hard-coded C:/ path + env variable
data_dir <- exp_dir
output_data_dir <- file.path(exp_dir, "output_data")
dir.create(output_data_dir, showWarnings = FALSE)

Tundra_Flux_raw <- readRDS(file.path(data_dir, "Tundra_Flux_raw_v1.rds"))
# df1 <- read.csv(file.path(data_dir, "df_1.csv"), stringsAsFactors = FALSE)  # #CHANGES: removed - no Maes et al. data used
nrow(Tundra_Flux_raw)   # 40160 raw measurements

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
# plant_height is Mean_H                       #CHANGES: added (needed by df_1b vegetation section)
# site_name is Site                            #CHANGES: added (df_2 metadata)
# country is Country                           #CHANGES: added (df_2 metadata)
# altitude is Altitude                         #CHANGES: added (df_2 metadata)
# warming_start_year is Exp_Warming_Start      #CHANGES: added (df_3 Duration)
# otc_height is Height_OTC                     #CHANGES: added (df_2 metadata)
# plot_size is Plot_Size                       #CHANGES: added (df_2 metadata)
# flux_plot_size is Flux_Plot_Size             #CHANGES: added (df_2 metadata)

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
    Machine_Type = machine_type,
    Mean_H = plant_height,                 # #CHANGES: added
    Site = site_name,                      # #CHANGES: added
    Country = country,                     # #CHANGES: added
    Altitude = altitude,                   # #CHANGES: added
    Exp_Warming_Start = warming_start_year,# #CHANGES: added
    Height_OTC = otc_height,               # #CHANGES: added
    Plot_Size = plot_size,                 # #CHANGES: added
    Flux_Plot_Size = flux_plot_size        # #CHANGES: added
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

# #CHANGES: factors -> character, Date as Date (as in the original script)
Tundra_Flux_raw <- Tundra_Flux_raw %>%
  mutate(
    Exp_ID = as.character(Exp_ID),
    Plot_ID = as.character(Plot_ID),
    Treatment = as.character(Treatment),
    Date = as.Date(Date)
  )

# #CHANGES: ALA_1 used clear chambers; Maes et al. kept only night-time values with PAR < 5 umol m-2 s-1.
# #CHANGES: Applied to the raw measurements, before daily averaging (strict "<", as written; drops rows with PAR = 5.0).
table(ALA_1_PAR_ge5 = Tundra_Flux_raw$Exp_ID == "ALA_1" & Tundra_Flux_raw$par >= 5)
Tundra_Flux_raw <- Tundra_Flux_raw %>%
  dplyr::filter(Exp_ID != "ALA_1" | (!is.na(par) & par < 5))

# #CHANGES: plot-level DAILY means, as in Maes et al. ("plot-specific daily average ER").
# #CHANGES: Method of the repository 0_additional_data.R ("upgraded" workflow: means with na.rm, NaN -> NA, n_ counts),
# #CHANGES: with Plot_ID added to the grouping. Site/method metadata is constant within a site-year, kept with first().
daily_group_vars <- c("Dataset_ID", "Exp_ID", "Year", "Plot_ID", "Treatment", "Date")

flux_mean_vars <- c(
  "gC_CO2", "par",
  "Air_Temp", "Soil_Temp",
  "SM", "water_table",
  "thaw_depth", "chamber_temperature",
  "Tot_Vascular", "Decid_Shrubs",
  "Evergr_Shrubs", "Forbs",
  "Graminoids", "Lichens", "Mosses",
  "Mean_H", "BM",                    # #CHANGES: plant_height is renamed Mean_H above
  "OL_D", "BD_Org", "BD_Min",
  "CN_Org", "CN_Min",
  "SOC_Org", "SOC_Min",
  "SON_Org", "SON_Min",
  "SOM_Org", "SOM_Min",
  "pH_Org", "pH_Min",
  "Julian_Day", "N_Coord_Plot", "E_Coord_Plot", "soil_moisture_plot"   # #CHANGES: added, constant within a plot-day
)
meta_vars <- c("Site", "Country", "Altitude", "Temp_Annual", "Prec_Annual", "Exp_Warming_Start",
               "Height_OTC", "Plot_Size", "Flux_Plot_Size", "MM", "Time", "Machine", "Machine_Type",
               "vegetation_type", "veg_survey_year", "soil_survey_year")   # #CHANGES: needed by df_1b (df_2 metadata) and df_3
meta_vars <- intersect(meta_vars, names(Tundra_Flux_raw))

Tundra_Flux_daily_means <- Tundra_Flux_raw %>%
  group_by(across(all_of(daily_group_vars))) %>%
  summarise(across(all_of(flux_mean_vars), ~ mean(.x, na.rm = TRUE)),
            across(all_of(meta_vars), ~ dplyr::first(.x)),
            .groups = "drop")

Tundra_Flux_daily_counts <- Tundra_Flux_raw %>%
  group_by(across(all_of(daily_group_vars))) %>%
  summarise(across(all_of(flux_mean_vars), ~ sum(!is.na(.x)), .names = "n_{.col}"), .groups = "drop")

Tundra_Flux_raw <- Tundra_Flux_daily_means %>%     # #CHANGES: object name kept so the rest of the script is unchanged
  left_join(Tundra_Flux_daily_counts, by = daily_group_vars, relationship = "one-to-one", na_matches = "na") %>%
  mutate(across(where(is.numeric), ~ replace(.x, is.nan(.x), NA_real_)))
nrow(Tundra_Flux_raw)   # plot-days in the growing season

# #CHANGES: outlier removal as in Maes et al. (2024, Methods): daily ER values outside mean +/- 3 SD WITHIN A DATASET are removed.
# #CHANGES: Dataset = Dataset_ID (site x year); CTL and OTC pooled; growing-season daily values only; applied once. See CHANGES.md.
n_before_outliers <- nrow(Tundra_Flux_raw)
Tundra_Flux_raw <- Tundra_Flux_raw %>%
  group_by(Dataset_ID) %>%
  mutate(
    ER_mean = mean(gC_CO2, na.rm = TRUE),
    ER_sd   = sd(gC_CO2, na.rm = TRUE),
    outlier_3SD = !is.na(gC_CO2) & !is.na(ER_sd) & abs(gC_CO2 - ER_mean) > 3 * ER_sd
  ) %>%
  ungroup()
Tundra_Flux_raw %>% dplyr::filter(outlier_3SD) %>% count(Exp_ID, sort = TRUE)   # outliers per site
Tundra_Flux_raw <- Tundra_Flux_raw %>%
  dplyr::filter(!outlier_3SD) %>%
  dplyr::select(-ER_mean, -ER_sd, -outlier_3SD)
cat("daily values before:", n_before_outliers, "| removed:", n_before_outliers - nrow(Tundra_Flux_raw),
    "(", round(100 * (n_before_outliers - nrow(Tundra_Flux_raw)) / n_before_outliers, 2), "% ) | after:", nrow(Tundra_Flux_raw), "\n")

# #CHANGES: keep only datasets (site x year) that have BOTH CTL and OTC measurements, as in Maes et al.
# #CHANGES: (every Dataset_ID in their df_1.csv has both treatments). A dataset with only control samples
# #CHANGES: cannot give an effect size. Here it removes ITA_3_ER_2021 and ITA_4_ER_2021.
datasets_one_treatment <- Tundra_Flux_raw %>%
  group_by(Dataset_ID) %>%
  summarise(has_CTL = any(Treatment == "CTL"), has_OTC = any(Treatment == "OTC"), .groups = "drop") %>%
  dplyr::filter(!(has_CTL & has_OTC))
datasets_one_treatment   # datasets that are dropped

Tundra_Flux_raw <- Tundra_Flux_raw %>%
  dplyr::filter(!Dataset_ID %in% datasets_one_treatment$Dataset_ID)


# #CHANGES: put Exp_ID first, so the file has the same leading columns as df_1.csv
df1_final <- Tundra_Flux_raw %>%
  dplyr::relocate(Exp_ID, Plot_ID, N_Coord_Plot, E_Coord_Plot, Treatment, Year, Dataset_ID, Date, Julian_Day)

# final checks
# Check number of daily values (plot-days) per treatment
df1_final %>%
  count(Treatment)

# Check number of datasets (site x year) and sites
length(unique(df1_final$Dataset_ID))
length(unique(df1_final$Exp_ID))

# View final dataset
# View(df1_final)  # #CHANGES: commented out so the script can also run non-interactively


# save data
# #CHANGES: same file name as the original script; df_1a and df_1b read this file instead of df_1.csv
write.csv(df1_final, file.path(output_data_dir, "df1_final.csv"), row.names = FALSE)


# to keep in mind: number of daily ER values (plot-days) per dataset and treatment
# #CHANGES: adapted from the n_gC_CO2 per-day plots
n_per_dataset <- df1_final %>% count(Dataset_ID, Exp_ID, Treatment, name = "n_days")

ggplot(n_per_dataset, aes(x = reorder(Exp_ID, n_days, FUN = median),
                          y = n_days)) +
  geom_boxplot(fill = "cornflowerblue") +
  coord_flip() +
  labs(
    x = "Experiment",
    y = "Number of daily ER values (plot-days) per dataset and treatment",
    title = "Daily ER values by experiment"
  ) +
  theme_bw()
