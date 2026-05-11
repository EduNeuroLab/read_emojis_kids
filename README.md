data/
Contains input data files used by the analysis scripts. This includes .mat files with extracted GLM beta coefficients and and Selectivity indices per subject, ROI, epxeriment and timepoint, as well as .xlsx files with SLRT-II reading fluency scores (word and pseudoword percentile ranks).

Correlation/
Scripts for correlating neural selectivity indices (SIs) from both experiments with behavioral reading scores (SLRT-II) and with each other. Tests whether pre-school symbolic language processing predicts later reading ability.

Behavioral/
Scripts for extracting and statistically comparing behavioral performance (accuracy and reaction time) from both experiments across timepoints, including rmANOVAs and reading score change analyses.

Exp1_localizer_analyses/
Scripts for the visual category localizer (Experiment 1). Includes beta extraction, computation of selectivity indices, bar plot figures, and repeated-measures ANOVAs across visual categories and timepoints.

Exp2_emoji_analyses/
Scripts for the symbolic language/emoji task (Experiment 2). Includes beta extraction, language vs. color selectivity indices, bar plots, boxplots, and repeated-measures ANOVAs across timepoints.

helper/
Helper/utility scripts used across multiple analyses. These are called by other scripts and are not meant to be run directly.
