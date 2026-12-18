# Experiment daily_values/without_outliers - Tundra Flux database only, plot-level DAILY values, outliers removed (Maes et al. mean ± 3 SD rule)

Prepared 6 December 2026 (Claude). This experiment repeats `raw/without_outliers` with **plot-level daily means** instead of single measurements, with the aim of replicating Maes et al. (2024, *Nature* 629:105–113, doi:10.1038/s41586-024-07274-7) as closely as possible using only Tundra Flux (TF) data.
Everything not listed here is identical to `raw/without_outliers` (see its CHANGES.md §1–§9). Every edited line is tagged `#CHANGES` / `# CHANGES: ... + Claude`.

## 1. Input

- `Tundra_Flux_raw_v1.rds` (copied from `data/tundraflux_db/`, md5 `cc50550dc67588e53cfa40f71a31b5ae`, 40,160 measurements). This file holds every measurement, so the daily averaging and outlier removal can be done here, in a documented way.
- **Not used:** Maes `df_1.csv`; the TF daily file `Tundra_Flux_daily_v1.rds`; the TF column `outlier_flag`.
  - Why not the TF daily file: it was checked (6 Dec 2026) and matches plot × day means of the raw file, but for soil temperature at ALA_1 (and about 40 other plot-days) it keeps one value of the day instead of the mean. It also contains outliers and has no outlier flag.
  - Why not `outlier_flag`: it comes from a different rule (median/MAD, |modified z| > 2.5 per site-year, flagged on raw values; `data/tundraflux_db/code/03_outlier_removal.R`), not the Maes rule.

## 2. What Maes et al. did (Methods), and how each step is copied

| Step | Maes et al. 2024 | Here (`0_additional_data.R`) |
|---|---|---|
| 1. ALA_1 night-time | ALA_1 used clear chambers, so only night-time values with PAR < 5 µmol m⁻² s⁻¹ were used | Raw ALA_1 rows kept only if `par < 5` (before averaging) |
| 2. Daily values | "plot-specific daily average ER" (g CO₂ m⁻² d⁻¹), supplied by the data providers | Mean per `Dataset_ID × Plot_ID × Treatment × Date` |
| 3. Season | June–August; AUS_1 October–February | Unchanged filter |
| 4. Outliers | ER outside mean ± 3 SD "within a dataset" removed (339 points, 0.8%) | without_outliers only: see §3, decisions B and C |
| 5. Effect sizes | Growing-season mean, SD and n per treatment per dataset → Hedges' SMD | Unchanged (df_1a), now on daily values |

The repository has **no** Maes outlier or averaging code, because their `df_1.csv` was already cleaned. The Methods text is therefore the only reference.

## 3. Decisions and justifications

**A. ALA_1 PAR cut-off: strict `< 5`.**
PAR (photosynthetically active radiation) measures how much light reaches the plants. With clear chambers, light makes plants photosynthesise, so the chamber measures net CO₂ exchange (respiration minus uptake), not respiration alone. Measuring in the dark (PAR close to 0) means only respiration is measured. Maes et al. wrote "PAR < 5", so `<` is used as written. In the TF data all ALA_1 rows are already labelled night-time and PAR is at most 5.0, so this only removes the **18 raw rows with PAR exactly 5.0** (3 plot-days lost). The effect is negligible, but the step matches the paper exactly.

**B. Outlier mean and SD: CTL and OTC pooled per dataset.**
- The paper says "within a dataset", and a dataset is defined as a site × experiment × measurement year (our `Dataset_ID`), which contains both treatments. Nothing in the text mentions treatment.
- Computing mean and SD separately per treatment would be a different rule. It would also make the treatment groups more alike, because each group would be trimmed towards its own mean, which shrinks the warming effect being tested.
- With the treatments pooled, a value is flagged only if it is extreme for the whole site-year. A real warming effect is a shift of a fraction of an SD, so it is very unlikely to be removed as an "outlier". Removal is therefore neutral with respect to the treatment contrast.
- Check: this setting removes 0.89% of daily values, close to the 0.8% Maes reported.

**C. Outlier rule uses growing-season days only.**
- The effect sizes use only growing-season data, so the mean and SD that define "extreme" should come from the same data. Including off-season days, when ER is much lower, would inflate the SD and widen the ±3 SD window, so fewer real growing-season outliers would be caught.
- The data the Maes data providers supplied were growing-season data for this analysis.
- The rule is applied **once**: the mean and SD are not recalculated after the first removal. The paper describes a single pass.

**D. Daily averaging method.** The repository's `0_additional_data.R` ("upgraded" workflow) is used: `mean(na.rm = TRUE)` per variable, NaN → NA, plus `n_*` columns giving the number of measurements behind each daily mean. Two changes were made:
- `Plot_ID` was added to the grouping, because Maes used plot-level daily values.
- Site and method metadata (Site, Country, Altitude, Exp_Warming_Start, Height_OTC, plot sizes, MM, Time, Machine, Machine_Type, vegetation_type, survey years) is kept with `first()`. These values are constant within a site-year, and df_1b (building `df_2.csv`) and df_3 (Duration) need them.
`plant_height` is averaged under its renamed name `Mean_H`. NOR_11 has no `Plot_ID` (NA). NA is kept as its own group, so NOR_11 daily values are treatment means.

**E. Order of steps.** Read raw → rename → `Dataset_ID` → growing season → types → ALA_1 PAR filter → daily means → outliers (without_outliers only) → keep datasets with both CTL and OTC → write `output_data/df1_final.csv`. The season filter works on dates, so its position relative to the averaging does not change the result. The CTL+OTC filter comes last, so it also catches datasets that lose all of one treatment.

## 4. Numbers (from running `0_additional_data.R`, 6 Dec 2026)

- Raw measurements: 40,160. ALA_1 rows dropped by the PAR filter: 18.
- Growing-season plot-days after averaging: 17,583.
- Outliers removed (±3 SD, pooled, growing season): **156 of 17,583 (0.89%)**, mostly ALA_1 and GRE_6. The per-site counts are printed by the script. Rows in `df1_final.csv`: **17,409** (CTL 9,668, OTC 7,741).
- Datasets: **202** `Dataset_ID`s from 63 sites. `ITA_3_ER_2021` and `ITA_4_ER_2021` are dropped because they have control plots only.

## 5. Rmd files

Only text changes compared with `raw/without_outliers`: `exp_dir` → `daily_values/without_outliers`, "(daily values)" in the title, labels `[WITHOUT OUTLIERS | DAILY]` (colour unchanged, bold blue), and figure files `*_raw.pdf` → `*_daily.pdf`. Code, models and filters are unchanged.

**Open item (not applied, needs approval):** in an earlier test run on daily data, df_2b `model1_RMD` (both folders) and df_3 `RMADur_Age_Class_2` (without_outliers) failed with "Optimizer (nlminb) did not achieve convergence". The fix used for RMASM in raw (`control=list(optimizer="optim")`) converged in scratch tests, and `BFGS` gave the same estimates. If knitting stops at these chunks, this is the cause.

## 6. Reproducing

1. Check the md5 of `Tundra_Flux_raw_v1.rds` (§1).
2. Check or edit `exp_dir` at the top of each script, or set `TF_EXP_DIR`.
3. Run `0_additional_data.R`, then knit df_1a → df_1b → df_2a → df_2b → df_2c → df_2d → df_2f → df_3.
4. Compare with `raw/without_outliers` and with the sister daily folder using `output_data/df_2.csv` and the df_2a `model2`/`model4` summaries.

## Stale-output fixes: `-which()` filter, `rm()` safety lines, optimiser changes (12 December 2026, Claude)

Applied **identically** to `daily_values/with_outliers` and `daily_values/without_outliers` (Maes ±3 SD outlier rule). These are the same three fixes as in the `raw/` folders (see `raw/*/CHANGES.md` section 10 and project doc `claude/tundra_flux_raw_stale_output_fixes_CHANGES.md`). Every edited line is tagged `# CHANGES (12 Dec 2026): ... + Claude`. Tested by re-running the full pipeline (0_additional_data.R → df_3) on Linux (R 4.3.3, metafor 4.4.0).

**Why:** when a model failed, knitting either stopped or kept going and printed the *previous* model under the new heading ("stale output").

1. **Zero/NA filter fix** (df_1b, df_2b, df_2c, df_2d): every `x[-which(cond),]` became `x[!((cond) %in% TRUE),]`. That is 128 lines per folder. The original returned **zero rows** when no row matched; the result is identical whenever at least one row matches.
2. **`rm()` safety lines** (df_2b, df_2c, df_2d, df_2f, df_3): `suppressWarnings(rm(NAME))` was added before each model assignment. That is 288 lines per folder. It changes no estimates; a failed fit now says "not found" instead of showing an older model.
3. **Optimiser switch to `uobyqa`** for every model that did not converge on at least one computer or dataset. The original line is kept, commented out, with the reason. The same switch is made in both folders so they stay comparable. There are 14 per folder:
   - **10 carried over from the raw folders:** df_2c `model1` SOM_Min, `RMASON_Min_ml`, `RMACN_Org_ml`; df_2d `RMAnull` (Decid_Shrubs pseudo-R²); df_2f `RMASONMINCTL`, `RMACNORGCTL`, `RMACN_Min_CTL_ml`, `RMAn` (OL_D_Plot_CTL pseudo-R²), `RMAOL_D_Plot_CTL_ml`, and `model` (SON_Min_CTL figure line).
   - **4 found in the daily runs:**

| Script | Model | Failed in | Note |
|---|---|---|---|
| df_2b | `model1_RMD` (effect of OTC on air temperature, RMD) | daily with_outliers | This was an open item in this file. The without_outliers copy already had an earlier `optimizer="optim"` edit; it now uses uobyqa so both folders match. |
| df_3 | `RMADur_Age_Class_2` (5–10 yr class) | daily without_outliers | Open item in this file; it stopped knitting. |
| df_3 | `RMADur_Age_Class_sign_zero_ml` (age-class pseudo-R²) | daily without_outliers | It stopped knitting. |
| df_2f | `RMASOILMOISTCTL` (soil-moisture context model) | daily without_outliers | The `rm()` line exposed it as "not found" instead of a stale print. |

**Re-knit:** after the fixes, all 9 scripts run with **0 errors and 0 stale outputs** in both folders. `daily_values/with_outliers/output_data` was fully regenerated, because its CSVs and figures predated the latest `df1_final.csv`.

**Note:** df_3's YAML lists `word_document` first, so RStudio's Knit button makes a .docx. The HTML was rendered with `rmarkdown::render(..., output_format = "html_document")`, and the YAML is unchanged.
