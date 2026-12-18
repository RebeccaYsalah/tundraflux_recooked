# Experiment raw/without_outliers_maes_method - Tundra Flux only, raw measurements, outliers removed with the Maes et al. rule

Prepared 8 December 2026 (Claude). This folder is a copy of `raw/without_outliers`. The **only** difference is the outlier rule. Every edit is tagged `#CHANGES` / `# CHANGES: ... + Claude`.
The CHANGES.md of `raw/without_outliers` is kept below (§1–§9) for everything else. Where it describes the TF `outlier_flag` step, read §0 instead.

## 0. Outlier rule in this folder (replaces the TF outlier_flag step)

**Rule (Maes et al. 2024, Nature 629:105–113, Methods):** ER values outside mean ± 3 SD within a dataset are removed.

**Implementation (`0_additional_data.R`):**
- The `outlier_flag` filter straight after `readRDS()` is removed. The TF flag is not used at all.
- After the growing-season filter and before the CTL+OTC filter, the script computes the mean and SD of `gC_CO2` per `Dataset_ID` and removes values with |value − mean| > 3 SD, in a single pass.
- The script prints the counts per site and in total.

**Decisions (the same as in `daily_values/without_outliers`, see its CHANGES.md §3):**
- **Dataset = `Dataset_ID`** (site × year), the paper's own definition of a dataset.
- **CTL and OTC pooled.** The paper says "within a dataset", not per treatment. A per-treatment rule would trim each group towards its own mean and shrink the warming contrast that is being tested. With pooling, a value is removed only if it is extreme for the whole site-year, so the rule is neutral with respect to the treatment.
- **Growing-season values only.** The mean and SD come from the same data the effect sizes use. Off-season values (much lower ER) would inflate the SD and widen the ±3 SD window.
- **Applied once**, as the paper describes.
- **Applied to raw measurements, not daily means.** Maes et al. applied the rule to daily values. This experiment has no daily averaging, so the rule is applied to the measurements themselves. At sites with several measurements per day (e.g. ALA_1), the SD then includes within-day variation, so the removed set can differ from a daily-value version. See `daily_values/without_outliers` for the daily version.
- **No ALA_1 PAR < 5 filter**, so this folder differs from `raw/without_outliers` only in the outlier rule. In the TF data that filter would remove just 18 rows with PAR = 5.0.

**Result (run 8 Dec 2026):** 25,149 growing-season measurements; **210 removed (0.84%)** from 36 sites, mostly ALA_1 (129) and GRE_6 (22); 24,939 kept. 202 Dataset_IDs from 63 sites.
For comparison: the TF flag removes 278 growing-season rows in `raw/without_outliers`; Maes et al. reported 0.8%.

**Rmd files:** text-only changes: `exp_dir` → `raw/without_outliers_maes_method`, "(Maes method)" in the title, labels `[WITHOUT OUTLIERS - MAES]` (colour unchanged, bold royal blue). df_3 was copied from the version saved on 8 Dec 2026.

**Open item:** if knitting stops at a model with "Optimizer (nlminb) did not achieve convergence", the RMASM fix (`control=list(optimizer="optim")`) is the likely remedy. It is not applied without approval.

---

# Experiment raw/without_outliers - Tundra Flux database only, raw measurements, outliers removed

Prepared 4 December 2026. Every edit inside the scripts is marked `#CHANGES`, and this file lists all of them.

## 1. Purpose

This experiment reruns the Maes et al. (2024) ecosystem respiration (ER) meta-analysis and meta-regressions using **only** the
Tundra Flux database file `Tundra_Flux_raw_v1.rds`. Nothing from Maes et al. is read: not `df_1.csv`, `df_2.csv`,
`Dataset_ID.csv` or `Forestplot_horiz_weights_fig.csv`. The Tundra Flux values are treated as ground truth, so they are not checked or corrected.

**Outlier handling in this folder:** rows that the TF database flags as outliers (`outlier_flag == "outlier"`; 285 rows in total, 278 inside the growing season) are removed right after reading the data.
The sister folder `raw/with_outliers` is identical except for this one step. Comparing the two folders shows how much the flagged outliers affect the results.

## 2. Key terms

| Term | Meaning here |
|---|---|
| **Dataset_ID** | One site in one year, written `{site_id}_ER_{year}` (e.g. `ALA_1_ER_2009`). This is the unit of the meta-analysis. |
| **CTL / OTC** | Control plots / open-top chamber plots. OTCs are small transparent chambers that passively warm the plot. |
| **Hedges' SMD** | Standardised mean difference: (mean OTC - mean CTL) / pooled SD, multiplied by a small-sample correction J. It has no units. 0.2 / 0.5 / 0.8 are conventionally read as small / medium / large effects. It is calculated with `metafor::escalc("SMD", ...)`. |
| **ROM** | Log ratio of means, ln(mean OTC / mean CTL). 100*(exp(ROM)-1) gives the percentage change in ER with warming. |
| **Sampling variance** | The uncertainty of each effect size (`Hedges_SMD_VARIANCE`). Its inverse is the dataset's weight in the meta-analysis. |
| **Meta-analysis** | A weighted average of the effect sizes over all datasets (`df_2a`). Here it is a multilevel model (`rma.mv`) with random effects for experiment and year. |
| **Meta-regression** | The same model with a moderator added (`mods = ~ X`). It tests whether X explains why warming effects differ between datasets (`df_2b`-`df_2f`, `df_3`). |
| **CAR structure** | Continuous-time autoregressive random effect: it allows years that are close together in the same experiment to be correlated (`struct="CAR"`). |
| **Driver SMD (`SMD_*`)** | The same Hedges SMD, calculated for an environmental variable (e.g. soil temperature) instead of ER. It measures how much the OTC changed that driver. |
| **`*_CTL`** | Mean of a driver in the control plots. It is used as a "context" moderator in `df_2f`. |

## 3. Folder contents and run order

```
raw/without_outliers/
├── Tundra_Flux_raw_v1.rds      input (copy of data/tundraflux_db/Tundra_Flux_raw_v1.rds, md5 cc50550dc67588e53cfa40f71a31b5ae)
├── 0_additional_data.R         1. reshape the TF data into the df_1.csv format      -> output_data/df1_final.csv
├── df_1a_effect_size_response_ER.Rmd   2. ER effect sizes per Dataset_ID           -> output_data/dfSummary.csv
├── df_1b_effect_size_drivers.Rmd       3. driver effect sizes + TF df_2.csv        -> output_data/SMD*.csv, RMD*.csv, drivers.csv, df_2.csv
├── df_2a_meta-analysis.Rmd             4. overall meta-analysis, Fig. 2           -> output_data/Fig_2_raw.pdf, weights.csv, Forestplot_horiz_weights_fig.csv
├── df_2b_meta-regression_climate.Rmd   5. climate drivers
├── df_2c_meta-regression_soil.Rmd      6. soil drivers                             -> Fig_4_*, Ext_Fig_3_a-c
├── df_2d_meta-regression_veg.Rmd       7. vegetation drivers                       -> Ext_Fig_3_d-e
├── df_2f_meta-regression_context-depend.Rmd  8. context dependencies              -> Fig_5_*
├── df_3_meta-regression_duration.Rmd   9. warming duration                         -> Fig_3_*
├── output_data/                all outputs of this experiment
└── CHANGES.md                  this file
```

Run the scripts in the order above, because each one reads the outputs of the earlier ones. `df_2e` (microbial) is not included: the TF database has no microbial data.

**Paths.** Every script starts with
`exp_dir <- Sys.getenv("TF_EXP_DIR", "C:/Users/c.brown/Chloe Stuff/Uni/Capstone/tundra_flux_db_metareg/raw/without_outliers")`.
If the folder is moved, edit that one line in each script, or set the environment variable `TF_EXP_DIR`. The scripts no longer use
`config.R` or `here()` from the git repository.

## 4. Changes per script

### 0_additional_data.R (structure of the repository version kept; merging removed)
1. Paths now point to this folder, and `Tundra_Flux_raw_v1.rds` is read from it. `df_1.csv` is **not** read.
2. **Outlier step**: `filter(is.na(outlier_flag) | outlier_flag != "outlier")` straight after `readRDS()`, with the counts printed before and after.
3. Columns renamed with the same TF → Maes mapping as the original. These renames were added: `plant_height→Mean_H`, `site_name→Site`,
   `country→Country`, `altitude→Altitude`, `warming_start_year→Exp_Warming_Start`, `otc_height→Height_OTC`,
   `plot_size→Plot_Size`, `flux_plot_size→Flux_Plot_Size`.
4. `Dataset_ID = {Exp_ID}_ER_{Year}` (unchanged).
5. Growing-season filter (unchanged): June–August, or October–February for AUS_1.
6. `Exp_ID`, `Plot_ID` and `Treatment` are converted to character and `Date` to a Date, as in the original.
6b. **Only datasets with both CTL and OTC are kept** (added 4 Dec 2026, on request). Any Dataset_ID without both treatments is dropped
   after the outlier and growing-season filters. This matches Maes et al.: every Dataset_ID in their `df_1.csv` has both treatments (0 of 65 have only one).
   Here it removes `ITA_3_ER_2021` and `ITA_4_ER_2021`, which only have control samples, leaving 202 Dataset_IDs.
7. **Removed:** both daily-averaging workflows, every merge with `df1`, the df1-vs-TF comparison plots and the coalesce step.
   This is the raw-measurement experiment, so every measurement is kept as its own row.
8. Output: `output_data/df1_final.csv` (same file name as the original), with the same leading columns as `df_1.csv`.
9. `View()` is commented out so the script can also run non-interactively. The final count plot now shows measurements per dataset and treatment.

### df_1a_effect_size_response_ER.Rmd
1. Paths now point to this folder.
2. The input `df_1.csv` is replaced by `output_data/df1_final.csv`.
3. `DS_final[,-c(1)]` is removed. It deleted the row-number column of `df_1.csv`; in `df1_final.csv` the first column is `Exp_ID`.
4. The first chunk is renamed `load data` → `set paths`. Two chunks shared the label `load data`, which stops knitting (a bug already present in the repository version).
5. The calculation itself is unchanged: group by Dataset_ID × Treatment, take the mean, SD and n of `gC_CO2`, then `escalc` for SMD, MD and ROM.

### df_1b_effect_size_drivers.Rmd
1. Paths and input changed, and `DS_final[,-c(1)]` removed, as in df_1a.
2. The microbial chunks (`microbial`, `microbial 2`) are set to `eval=FALSE`, and the microbial lines in the merge are commented out. The TF database has no microbial data.
3. **SOM_Min and pH_Min re-enabled.** They were commented out because the open-access Maes data lacked them, but the TF database
   has them (about 22 and 21 datasets). The re-enabled parts are the SMD and RMD blocks, the merge into `drivers`, the CSV writes, and `col_order`.
4. The dataset list now comes from the TF data. Before, it came from Maes `Dataset_ID.csv`.
5. The manual removal of SVA_6 2003–2007 bulk-density SMDs is no longer applied. It was a Maes-specific correction, and TF values are taken as ground truth.
6. **New last chunk `build df_2 from TF`** (the only addition). It writes `output_data/df_2.csv` with the same column names as Maes `df_2.csv`:
   ER effect sizes (from df_1a), driver SMDs and control means (from `drivers`), and site/method metadata (first non-missing value per
   Dataset_ID). `Duration = Year - Exp_Warming_Start`, which is the same definition as in Maes df_2. `Location` (not in TF) is filled with the site name.
   These are **not** created because the TF database has no equivalent: `Zone`, `PFprob`, `Soil_Moist_CAT`, `pH_Class`, `Soil_C_stock`, `Veg_Class`,
   `Ecoregion`, `NPP`, the microbial SMDs and the `*_year` / `*_strict_years` / `*_no_pseudorep` variants.

### df_2a_meta-analysis.Rmd
1. Paths changed, and `df_2.csv` is read from `output_data/` (the TF version).
2. The hard-coded reordering `levels(df$Exp_ID)[c(1:26, 30:33, …)]` is replaced. It was written for the 56 Maes experiments and gave NA Exp_IDs
   for the 63 TF sites. The new code does the same thing (country code alphabetically, then number) for any set of sites.
3. `vcalc()` and `model2.2` now use `df_complete`, the datasets that have an effect size. `vcalc` does not allow NAs (see §5).
4. Fig. 2 used to read Maes `Forestplot_horiz_weights_fig.csv`. The same table is now built from the TF results (pooled `model2` estimate +
   each dataset's SMD, CI and weight) and saved to `output_data/`.
5. Fig. 2: the y-axis limits are widened to the TF data range, and the annotation (est / Q / p) is taken from `model2` instead of the typed-in Maes values.

### df_2b_meta-regression_climate.Rmd
1. Paths changed, and the TF `df_2.csv` is read.
2. `RMASM` and `RMASM.R` (soil-moisture models): `control=list(optimizer="optim")`. The default optimiser (`nlminb`) did not
   converge on the TF data because the variance components are estimated at 0 (a boundary). `optim`, `uobyqa` and `BFGS` gave identical estimates.

### df_2c_meta-regression_soil.Rmd and df_2d_meta-regression_veg.Rmd
1. Paths changed, and the TF `df_2.csv` is read. Nothing else is changed. In df_2c, the SOM_Min and pH_Min models now run because df_1b provides those variables.

### df_2f_meta-regression_context-depend.Rmd
1. Paths changed, and the TF `df_2.csv` is read.
2. Every statement that uses a moderator **not in the TF database** (`Zone`, `PFprob`, `Soil_Moist_CAT`, `pH_Class`, `Soil_C_stock`,
   `Veg_Class`, `NPP`) is commented out. So is every statement that uses an object built from one of them (e.g. `RMAZONE`, or `df_sub` / `RMAn` while they
   hold such a subset). Each one is tagged `# #CHANGES: not run - uses …`. This was done with a parser, so no half-statements are left. Generic objects
   (`df_sub`, `RMAn`, `model`) only count as clean again once they are reassigned from available data, so no model silently uses a stale subset.
   **All models for the continuous `*_CTL` moderators still run** (Air/Soil temperature, soil moisture, SOM, SOC, SON, C:N, pH, BD,
   organic layer depth; organic and mineral).
3. Ext. Fig. 2 a–d are not created. They only show the unavailable categorical moderators and would be empty PDFs.

### df_3_meta-regression_duration.Rmd
1. Paths changed, and the TF `df_2.csv` is read.
2. The residual-vs-moderator plots use only the rows the model used (`model$not.na`). The TF `df_2` contains datasets without
   `Exp_Warming_Start` (so no Duration), and the old code failed with "lengths differ".

## 5. Data notes (structural only; values are not judged)

- After the growing-season filter: 204 Dataset_IDs from 63 sites. `ITA_3_ER_2021` and `ITA_4_ER_2021` contain only CTL measurements and
  are dropped in `0_additional_data.R` (step 6b), leaving **202 Dataset_IDs** that all have an effect size.
- With no NA effect sizes left, `Mean_SMD` in df_1a prints a number instead of NA. In df_2a, `df_complete` is now the same as `df`, and the code is kept as a safeguard.
- Some datasets have no `warming_start_year` or `machine_type` in TF. They are left out only of the models that use those variables.
- `escalc` warns "yi/vi = ±Inf recoded to NA" for some driver SMDs. This happens when all plots of a dataset share one plot-level value (SD = 0).

## 6. Testing done

The full pipeline was run in a Linux sandbox (R 4.3.3, metafor 4.4.0, dplyr 1.1.4, ggplot2 3.4.4, knitr 1.45, rmarkdown 2.25). The
Windows-only package `installr`, loaded by df_1a and df_1b but not used, was replaced by a dummy there. Results:
- all 9 scripts run with **0 errors** in both outlier folders;
- all 8 Rmd files **knit** to HTML;
- all figures that do not depend on unavailable moderators are written to `output_data/`.

Your Windows R version may differ, so small numerical differences in optimiser output are possible.

## 7. Reproducing

1. Check that `Tundra_Flux_raw_v1.rds` in this folder has the md5 above.
2. Check or edit `exp_dir` at the top of each script.
3. Run or knit in the order in §3.
4. To compare with `raw/with_outliers`, compare `output_data/df_2.csv` (per-dataset `Hedges_SMD`) and the `model2` / `model4` summaries from df_2a.

## 10. Stale-output fixes: `-which()` filter, `rm()` safety lines, optimiser changes (12 December 2026, Claude)

Applied **identically** to all three folders (`with_outliers`, `without_outliers`, `without_outliers_maes_method`). Every edited line is tagged `# CHANGES (12 Dec 2026): ... + Claude`. Tested by re-running the full pipeline on Linux (R 4.3.3, metafor 4.4.0) before and after the edits.

**Why:** df_2c, df_2d and df_2f knit with `error = TRUE`. When a model failed, R kept the *previous* object under the same name, so `summary(model1)` silently printed the previous model under the new heading ("stale output"). Example: in `without_outliers`, the "Hedges SMD > SOM_Min" heading showed the SOM_Org model.

### 10.1 `-which()` filter fix (df_1b, df_2b, df_2c, df_2d)
- **What:** every `x[-which(cond),]` became `x[!((cond) %in% TRUE),]`. That is 128 lines per folder: 91 in df_1b, 3 in df_2b, 26 in df_2c and 8 in df_2d. 13 of them drop exact-zero RMDs and 115 drop NAs.
- **Why:** when no row matches `cond`, `which()` is empty and `x[-integer(0),]` returns **zero rows**. The intended result is all rows. The new form keeps every row that does not match, and is identical to the original whenever at least one row matches.
- **Effect:** all 65 output CSVs per folder are **byte-identical** before and after. Only the two df_2c RMD models whose zero filter was re-enabled in §8 changed: "RMD > SOM_Min" and "RMD > pH_Min". Before, they crashed ("contrasts can be applied only to factors with 2 or more levels") and printed the SOM_Org/pH_Org model. They now report their own results.
- **For the write-up:** "The zero/NA filter was rewritten to avoid returning an empty table when no values match; results are identical wherever the original filter returned data."

### 10.2 `rm()` safety lines (df_2b, df_2c, df_2d, df_2f, df_3)
- **What:** `suppressWarnings(rm(NAME))` was added on the line before every model assignment (`NAME <- rma.mv(...)`) and every alias line (`model <- X`, `null.model <- X`). There are 288 per folder: 27 in df_2b, 96 in df_2c, 66 in df_2d, 82 in df_2f and 17 in df_3. Models fitted inside functions are not touched.
- **Effect on results:** none. If a fit fails, the output now says "object not found" instead of showing an older model.

### 10.3 Optimiser changes for models that did not converge (df_2c, df_2d, df_2f)
Convergence of some borderline models **depends on the computer**. Models fitted on Windows (your knitted HTMLs) and on Linux (the re-run) failed at different places. Every model that failed on **either** machine was changed in **all three folders**, so the folders stay comparable. In each case the **original line is kept, commented out**, with a note saying where it failed. The new line below it is identical except for `control=list(optimizer="uobyqa")` (or `"optim"` replaced by `"uobyqa"`). `uobyqa` is the optimiser df_3 already uses as its fallback.

| Script | Model (object) | Failed in (machine) | Original optimiser |
|---|---|---|---|
| df_2c | `model1`, effect of OTC, Hedges SMD > SOM_Min | without_outliers (Windows + Linux) | optim |
| df_2c | `RMASON_Min_ml` (pseudo-R² SON_Min) | without_outliers (Windows) | nlminb (default) |
| df_2c | `RMACN_Org_ml` (pseudo-R² CN_Org) | without_outliers_maes_method (Windows) | nlminb |
| df_2d | `RMAnull`, null model for Decid_Shrubs pseudo-R² | without_outliers (Windows); the stale Forbs null then caused the `anova()` "outcomes not equal" error | nlminb |
| df_2f | `RMASONMINCTL` (context model SON_Min_CTL) | without_outliers + maes_method (Windows) | nlminb |
| df_2f | `RMACNORGCTL` (context model CN_Org_CTL) | without_outliers_maes_method (Linux) | nlminb |
| df_2f | `RMACN_Min_CTL_ml` (pseudo-R² CN_Min_CTL) | with_outliers (Windows) | nlminb |
| df_2f | `RMAn`, null model for OL_D_Plot_CTL pseudo-R² | with_outliers (Windows) | nlminb |
| df_2f | `RMAOL_D_Plot_CTL_ml` (pseudo-R² OL_D_Plot_CTL) | with_outliers (Windows) | nlminb |
| df_2f | `model`, SON_Min_CTL regression line for the figure (near the end of the script) | without_outliers + maes_method (Windows); caused the 14 "object 'model' not found" errors | nlminb |

**Checks:** each model was refitted with nlminb, optim, uobyqa and optim/BFGS. Wherever more than one optimiser converged, the estimates agreed to at least 3–4 significant figures. For example, CN_Org_CTL (maes_method) gave −0.011067 with optim, uobyqa and BFGS. Where the original optimiser converged, switching to uobyqa did not change the printed estimates. For example, SOM_Min Hedges in with_outliers is 0.3257 [−0.028, 0.680] both before and after.

**For the write-up:** "For 10 of ~215 models per dataset, the default optimiser failed to converge on at least one computer; these were refitted with the `uobyqa` optimiser (metafor `control`), which gave the same estimates as the other optimisers that converged."

### 10.4 What changed in the results (Linux re-run, before vs after)
| Result | with_outliers | without_outliers | without_outliers_maes_method |
|---|---|---|---|
| df_2c Hedges SOM_Min | 0.326 [−0.03, 0.68], k = 13 (unchanged) | **was the stale SOM_Org model** → 0.381 [0.02, 0.74], p = 0.038, k = 14 | 0.326 (unchanged) |
| df_2c RMD SOM_Min | **was stale** → 0.80 [−0.33, 1.93], p = 0.17, k = 22 | **was stale** → 1.21 [−0.16, 2.58], p = 0.08, k = 22 | **was stale** → 0.80, p = 0.17, k = 22 |
| df_2c RMD pH_Min | **was stale** → −0.038 [−0.095, 0.019], p = 0.19, k = 21 | **was stale** → −0.037, p = 0.21, k = 21 | **was stale** → −0.038, p = 0.19, k = 21 |
| df_2f CN_Org_CTL | unchanged | unchanged | Linux: **failed** → −0.011, p = 0.55 (same as the Windows run) |
| Pseudo-R² `r2.loglik` (used in the manuscript) | unchanged | unchanged | unchanged |
| Pseudo-R² `r2.sigma` | changes for the switched models | " | " |

- **About `r2.sigma`:** this is a variance-based pseudo-R². The variance components here are close to 0 (a boundary), so `r2.sigma` divides tiny numbers and is unstable; values such as −478 or −7128 can appear. Use `r2.loglik`, as the manuscript does.
- **Everything else is unchanged:** every other model, p-value, figure and CSV is identical to before.
- **Windows:** the models that failed on your machine now have a fix in place. Re-knit, then check for any remaining "did not converge" message.

**Not changed:** the analysis logic, data, filters, model structures and the df_3 stray code fence (cosmetic).
