# Exp1_localizer_analyses

This folder contains all analysis scripts for **Experiment 1 (visual category localizer)**. The localizer used a block-design paradigm with 5 visual categories (words/pseudowords, faces, limbs, houses, objects) and was run at both timepoints (before and after first grade). Scripts should be run in the order listed below.

---

## Scripts

### `compute_SI_exp1.m`
Computes per-subject selectivity indices (SIs) for all 5 visual categories at both timepoints (loc1 = before first grade, loc2 = after first grade) for a chosen ROI. The SI formula is:

`SI = ((1 + β_current) − (1 + β_other)) / ((1 + β_current) + (1 + β_other))`

where `β_other` is the mean beta across all other categories. Also computes the developmental change in SI (loc2 − loc1). Saves one `.mat` file per category × timepoint combination.

**Run once per ROI.** Edit `Roi` in the USER SETTINGS section.

---

### `rmANOVA_SI_exp1.m`
Runs a repeated-measures ANOVA on selectivity indices from Experiment 1, with within-subject factors **time** (loc1/loc2) × **category** (words/limbs/faces/houses/objects). Loads SI `.mat` files produced by `compute_SI_exp1.m`. Follows up significant effects with Tukey-Kramer post-hoc comparisons.

**Run once per ROI.** Edit `roiName` in the USER SETTINGS section.

---

### `rmANOVA_betas_exp1.m`
Runs a repeated-measures ANOVA on raw GLM beta coefficients from Experiment 1, with within-subject factors **time** (loc1/loc2) × **category** (words/limbs/faces/houses/objects). Grayscale and colored versions of each category are averaged before entering the ANOVA. Follows up significant effects with Tukey-Kramer post-hoc comparisons.

**Run once per ROI.** Edit the file paths in the USER SETTINGS section.

---

### `bargraphs_SI_exp1_localizer_Fig1.m`
Generates bar plots of selectivity indices (SIs) for all 5 visual categories at both timepoints for a chosen ROI, with SEM error bars and individual subject dots overlaid. Also runs paired t-tests (with Holm–Bonferroni correction) comparing SI at t1 vs. t2 per category. Saves figures as `.tiff`, `.jpeg`, and `.pdf`.

**Run once per ROI.** Edit `roiName` in the USER SETTINGS section.

---

### `bargraphs_betas_exp1_localizer_SFig4.m`
Generates bar plots of raw GLM beta coefficients (% signal change) for all 5 visual categories at both timepoints for a chosen ROI, with SEM error bars and individual subject dots overlaid. Saves figures as `.tiff`, `.jpeg`, and `.pdf`.

**Run once per ROI.** Edit `ROI` in the USER SETTINGS section.


