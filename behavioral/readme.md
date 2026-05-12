# Behavioral

This folder contains scripts for extracting and statistically comparing behavioral data (accuracy and reaction time) from both experiments, as well as reading score analyses. Scripts should be run in the order listed: extraction scripts first, then comparison scripts.



## Experiment 1 — Visual Category Localizer

### `behavioral_performance_exp1_localizer.m`
Extracts per-subject mean hit rate (proportion correct) from the oddball detection task in Experiment 1 across all runs, for a chosen timepoint. Saves one `.mat` file per timepoint to the output directory.

**Run once per timepoint** (`t1` or `t2`). Edit `timepoint` in the USER SETTINGS section.



### `behavioral_reactiontime_exp2localizer.m`
Extracts per-subject mean reaction time (RT) from the Experiment 1 oddball detection task for a chosen timepoint. Excludes missed trials (RT = 0). Saves one `.mat` file per timepoint.

**Run once per timepoint** (`t1` or `t2`). Edit `timepoint` in the USER SETTINGS section.


### `behavioral_comparison_exp1_localizer_rmANOVA.m`
Loads performance and RT `.mat` files from both Experiment 1 extraction scripts and runs repeated-measures ANOVAs with one within-subject factor: **Time** (t1 vs. t2). Prints group means and SDs. RT units (seconds/ms) controlled by a toggle at the top.

**Run after** both extraction scripts have been run for t1 and t2.


## Experiment 2 — Symbolic Language / Emoji Task

### `behavioral_performance_exp2emoji.m`
Extracts per-subject mean performance (proportion correct) from Experiment 2 for a chosen timepoint, broken down by task (linguistic/color) and match condition (matching/mismatching). Missed trials (no button press) are excluded. Saves per-condition `.mat` files.

**Run once per timepoint** (`t1` or `t2`). Edit `timepoint` in the USER SETTINGS section.


### `behavioral_reactiontime_exp2emoji.m`
Extracts per-subject mean reaction times from Experiment 2 for a chosen timepoint, using the same trial structure as `behavioral_performance_exp2emoji.m`. Saves per-condition `.mat` files.

**Run once per timepoint** (`t1` or `t2`). Edit `timepoint` in the USER SETTINGS section.


### `behavioral_comparison_exp2_emoji_rmANOVA.m`
Loads behavioral `.mat` files from both Experiment 2 extraction scripts and runs repeated-measures ANOVAs on performance and RT with within-subject factors **Task** (linguistic/color) × **Time** (t1/t2). Also runs separate ANOVAs per timepoint (task effect only) and prints full summary statistics to the console.

**Run after** both extraction scripts have been run for t1 and t2.


## Reading Scores

### `reading_increase.m`
Tests whether SLRT-II reading scores (word or pseudoword fluency percentile ranks) improve significantly from before (t1) to after (t2) first grade. Runs a Lilliefors normality test, paired t-test, and Wilcoxon signed-rank test on valid subject pairs. Handles non-numeric entries in the Excel file (`<2`, `>96`, ranges). Produces a bar + spaghetti plot of individual trajectories and saves as `.tiff`, `.jpeg`, and `.pdf`.

Toggle between word and pseudoword reading by commenting/uncommenting the relevant lines in USER SETTINGS.
