# Data

This folder contains all input data files used by the analysis scripts across this repository. No scripts are stored here — see the individual analysis folders for the corresponding MATLAB scripts.


## Contents

### GLM Beta Coefficients (`betas/`)
Per-subject GLM beta coefficients (% signal change) extracted from both experiments, stored as `.mat` files. One file per ROI × timepoint combination.

- **Experiment 1 (localizer):** betas for 5 visual categories (words, faces, limbs, houses, objects) × grayscale/colored versions, at loc1 (before first grade) and loc2 (after first grade).
- **Experiment 2 (emoji task):** betas for 4 conditions (language match/mismatch, color match/mismatch) at emoji1 (before first grade) and emoji2 (after first grade).

Supported ROIs: `lh_mOTS_words`, `lh_pOTS_words`, `lh_OTS_limbs` (and `_odd` split-half variants).


### Selectivity Indices (`selectivity_indices/`)
Per-subject selectivity indices (SIs) computed from the beta coefficients, stored as `.mat` files.

- **Experiment 1:** SI per visual category vs. all others, at loc1 and loc2.
- **Experiment 2:** SI for language task vs. color task, at t1 and t2.

SI ranges from −1 to +1; positive values indicate a preference for the target condition.


### Reading Scores (`behavioral/readingscore_final.xlsx`)
SLRT-II reading fluency scores (Salzburger Lese- und Rechtschreibtest) for all participants at both timepoints, reported as percentile ranks relative to a normative sample. Contains both word reading (columns 1, 3) and pseudoword reading (columns 2, 4) at t1 and t2. Non-numeric entries (`<2`, `>96`, ranges such as `65–70`) are handled by the parsing functions in the analysis scripts.


### Behavioral Performance and Reaction Times (`behavioral/`)
Per-subject mean accuracy (proportion correct) and reaction time (RT) from both experiments, stored as `.mat` files. Saved by the extraction scripts in the `Behavioral/` folder.

- **Experiment 1:** hit rate and RT from the oddball detection task, at t1 and t2.
- **Experiment 2:** accuracy and RT broken down by task (linguistic/color) and timepoint (t1/t2).
