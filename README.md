# Code Repository — README

**Preliterate symbolic language processing sets the neural stage for learning to read**

Dalski, Schulz, Klaes, Pirsch, Meinhardt, Ukaj, Faßbender, Aguilera González, Cetin, de Haas, Shing, Schwarzer & Grotheer

AE Educational Neuroscience · Philipps-Universität Marburg


Analysis code: https://github.com/EduNeuroLab/read_emojis_kids

---

## Study Overview

Formal writing is evolutionarily recent, yet the brains of literate adults contain regions — the OTS-words subregions — that respond more strongly to written text than other stimuli. This repository contains MATLAB analysis scripts for a longitudinal fMRI study that tested if symbolic language processing lay the neural foundation for reading. We followed 17 children through their first year of literacy training and related neural responses (2 fMRI experiments) to text, symbolic language processing, and emerging reading skills. We found that middle OTS-words is engaged in symbolic language processing before children learn to read, and that this early engagement predicts later text-selectivity and reading ability. 


## Regions of Interest (ROIs)

- **mOTS-words** (middle OTS-words / VWFA-2): responds more to text than other visual categories.
- **pOTS-words** (posterior OTS-words / VWFA-1): responds more to text than other categories.
- **OTS-limbs**: adjacent control region responding preferentially to limbs. Used to test specificity of effects to OTS-words subregions.


## Experiments

- **Experiment 1 Visual category localizer**: Block-design paradigm (5 categories: texts/pseudowords, faces, limbs, houses, objects; oddball detection task). Used to estimate text selectivity and define functional ROIs (T ≥ 3, uncorrected). Run at both timepoints.
- **Experiment 2 Symbolic language task**: Children viewed pairs of emoji-like visual symbols (German compound nouns) and judged either whether the pair formed a meaningful compound noun (language task) or whether the two symbols shared the same color hue (color task). Run at both timepoints.


## Key Variables

- **Betas**: GLM response coefficients (regularized) per condition, per ROI, per subject, per timepoint. Stored as `.mat` files.
- **Selectivity Indices (SIs)**: `SI = ((1 + β_current) − (1 + β_other)) / ((1 + β_current) + (1 + β_other))`. Range −1 to +1; positive values indicate preference for the current condition relative to all others.
- **SLRT-II scores**: Salzburger Lese- und Rechtschreibtest reading fluency (real-word and pseudo-word), reported as percentile ranks relative to a normative sample. Stored as `.xlsx` files.


## Getting Started

Replace `/path/to/data` with your actual data root directory in each script. Every script has a **USER SETTINGS** section at the top where all paths, subject IDs, and key parameters are defined, edit only this section.

### Running scripts without preprocessing

The `data/` folder contains all extracted betas, selectivity indices, reading scores, and behavioral data needed to run the majority of the analysis scripts directly — **no preprocessing required**. The following folders can be run using only the provided data:

- `Exp1_localizer_analyses/` — all scripts (SI computation, ANOVAs, figures)
- `Exp2_emoji_analyses/` — all scripts (SI computation, ANOVAs, figures)
- `Correlation/` — all scripts
- `Behavioral/` — comparison and statistics scripts (`behavioral_comparison_*.m`, `reading_increase.m`)

The `Preprocessing/` folder would require the full raw fMRI dataset and software dependencies listed below.


## Repository Structure

```
.
├── data/
├── Preprocessing/
├── Exp1_localizer_analyses/
├── Exp2_emoji_analyses/
├── Behavioral/
├── Correlation/
└── Helper/
```

### `data/`
Contains all input data files used by the analysis scripts. This includes `.mat` files with extracted GLM beta coefficients and selectivity indices per subject, ROI, experiment, and timepoint, as well as `.xlsx` files with SLRT-II reading fluency scores (word and pseudoword percentile ranks) and `.mat` files with behavioral performance and reaction times from both experiments.

### `Preprocessing/`
Full preprocessing pipelines for both experiments (mrVista + FreeSurfer), plus beta extraction scripts. The preprocessing pipelines convert raw fMRI data to GLM beta coefficients and project parameter maps to the cortical surface. Beta extraction scripts loop over subjects and save per-subject betas and SEMs as `.mat` files into `data/`. **Requires the full raw dataset and all software dependencies.**

### `Exp1_localizer_analyses/`
Scripts for the visual category localizer (Experiment 1). Includes computation of selectivity indices, bar plot figures, and repeated-measures ANOVAs across visual categories (words, faces, limbs, houses, objects) and timepoints.

### `Exp2_emoji_analyses/`
Scripts for the symbolic language / emoji task (Experiment 2). Includes language vs. color selectivity indices, bar plots, boxplots, and repeated-measures ANOVAs across timepoints.

### `Behavioral/`
Scripts for extracting and statistically comparing behavioral performance (accuracy and reaction time) from both experiments across timepoints, including rmANOVAs and reading score change analyses.

### `Correlation/`
Scripts for correlating neural selectivity indices (SIs) from both experiments with behavioral reading scores (SLRT-II) and with each other. Tests whether pre-school symbolic language processing predicts later reading ability.

### `Helper/`
Utility scripts used across multiple analyses, including helper functions, ROI size computation, and inflated cortical surface visualizations. Not meant to be run directly.

---

## Software Dependencies

- **MATLAB** (update with the version used in your lab)
- **mrVista toolbox** — https://github.com/vistalab/vistasoft
- **FreeSurfer** — https://surfer.nmr.mgh.harvard.edu/
- **SPM** — https://www.fil.ion.ucl.ac.uk/spm/
- **itkGray** — for manual segmentation correction (Exp 1 preprocessing only)

---
