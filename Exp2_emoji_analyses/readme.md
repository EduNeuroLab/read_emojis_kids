# Exp2_emoji_analyses

This folder contains all analysis scripts for **Experiment 2 (symbolic language / emoji task)**. Children viewed pairs of emoji-like visual symbols and judged either whether the pair formed a meaningful compound noun (language task) or whether the two symbols shared the same color hue (color task). The experiment was run at both timepoints (before and after first grade).

---

## Scripts

### `calculate_SI_betas_emoji.m`
Computes per-subject selectivity indices (SIs) for the language vs. color task contrast at both timepoints for a chosen ROI. The SI formula is:

`SI = ((1 + β_language) − (1 + β_color)) / ((1 + β_language) + (1 + β_color))`

where `β_language` and `β_color` are means across match and mismatch trials respectively. SI > 0 indicates a stronger response during the language task. Saves one `.mat` file per timepoint.



### `rmANOVA_SI_emoji.m`
Runs a series of one-sample t-tests and a repeated-measures ANOVA on Experiment 2 SIs (language vs. color). Tests include: overall task effect across time, task effect at t1, task effect at t2, Task × Time interaction (paired t-test), and an rmANOVA for the time effect. Prints full statistics to the console.



### `rmANOVA_betas_emoji.m`
Runs a repeated-measures ANOVA on raw Experiment 2 beta coefficients across both timepoints, with within-subject factors **time** (t1/t2) × **task** (language/color). Match and mismatch trials are averaged within each task before the ANOVA. Follows up with Tukey-Kramer post-hoc comparisons.



### `rmANOVA_betas_emoji_seperate_timepoints.m`
Runs two separate repeated-measures ANOVAs on raw Experiment 2 betas — one per timepoint — with within-subject factors **task** (language/color) × **match** (matching/mismatching). Tests the task × match structure independently at each timepoint.



### `bargraphs_betas_exp2_emoji.m`
Generates bar plots of raw GLM beta coefficients (% signal change) for the language and color tasks at both timepoints for a chosen ROI. Match and mismatch trials are averaged within each task. Individual subject dots are overlaid. Saves figures as `.tiff`, `.jpeg`, and `.pdf`.



### `bargraphs_SI_emoji_t1_t2.m`
Generates bar plots of per-subject SIs (language vs. color task) at both timepoints for a chosen ROI, with SEM error bars and individual subject dots. Color SI is derived as the negative of the language SI. Saves figures as `.tiff`, `.jpeg`, and `.pdf`.


### `boxplots_SI_emoji_t1_t2.m`
Generates boxplots of per-subject SIs (language vs. color task) at both timepoints for a chosen ROI. Produces two figure versions: (1) outliers only shown as open circles, (2) all subject dots with jitter. Uses custom box drawing for fine-grained styling. Saves both versions as `.tiff`, `.jpeg`, and `.pdf`.

