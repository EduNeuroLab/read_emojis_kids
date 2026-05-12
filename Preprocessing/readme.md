# Preprocessing

This folder contains the full preprocessing pipelines for both experiments, as well as the beta extraction scripts that feed into all downstream analyses. Scripts should be run in the order listed below: preprocessing first, then beta extraction.

## Preprocessing Pipelines

### `preprocessing_pipeline_exp1_localizer.m`
Full preprocessing pipeline for **Experiment 1 (visual category localizer)**, run once per subject per timepoint. The pipeline covers:

1. Directory setup (mrVista session and anatomy folders)
2. T1 conversion from FreeSurfer `.mgz` to NIfTI
3. Class file (tissue segmentation) creation from `ribbon.mgz` via `fs_ribbon2itk`
4. **Prompted pause** for manual segmentation correction in itkGray — save the corrected file as `t1_class.nii.gz` before continuing
5. FreeSurfer surface reconstruction update (`fs_wm_reinstall_longi`)
6. mrVista session initialization, slice-time correction, and within-scan motion compensation
7. Between-scan motion compensation (all runs aligned to a reference scan)
8. Mean map and tSNR map computation (data quality check)
9. GLM fitting for three scan groupings: all runs / odd runs only / even runs only
10. Contrast computation (words, faces, limbs, houses, objects vs. all)
11. Interactive inplane-to-volume alignment (`rxAlign`)
12. Projection of parameter maps onto FreeSurfer cortical surfaces

**Run once per subject per timepoint.** Edit the USER SETTINGS section at the top (subject IDs, session IDs, paths, scan date).


### `preprocessing_pipeline_exp2_emoji.m`
Preprocessing pipeline for **Experiment 2 (symbolic language / emoji task)**, run once per subject per timepoint. Follows the same motion correction, GLM, and surface projection steps as the Exp 1 pipeline, with two key differences:

- Uses Experiment 2 parfiles and contrasts (language vs. color task; match vs. mismatch)
- Does **not** run a new FreeSurfer recon — the T1 NIfTI and corrected class file are copied directly from the Experiment 1 longitudinal recon output

**Must be run after Experiment 1 preprocessing is complete** for the same subject. Edit the USER SETTINGS section at the top.



## Beta Extraction

### `extract_betas_exp1_localizer.m`
Extracts GLM beta coefficients and SEMs from Experiment 1 for all subjects, for a chosen ROI and timepoint. Loops over subjects, loads the ROI into mrVista, runs the GLM on the ROI time course, and saves per-subject betas and SEMs for all 10 conditions (5 categories × grayscale/colored). Also computes category-level averages by collapsing across grayscale and colored versions.

**Run once per ROI × timepoint combination.** Supported ROIs: `lh_mOTS_words`, `lh_pOTS_words`, `lh_OTS_limbs` (and `_odd` split-half variants). Timepoints: `loc1` (before first grade), `loc2` (after first grade).

Output: one `.mat` file per ROI × timepoint, e.g. `lh_mOTS_words_odd_loc1_betas.mat`, containing `betas_all`, `sems_all`, `betas_avg`, `sems_avg`, `betas_mean`, `sems_mean`, and metadat


### `extract_betas_exp2_emoji.m`
Extracts GLM beta coefficients and SEMs from Experiment 2 for all subjects, for a chosen ROI and timepoint. Loops over subjects, loads the ROI into mrVista, and extracts betas and SEMs for the 4 Exp 2 conditions: language task matching, language task mismatching, color task matching, color task mismatching (GLM conditions 4–7).

**Run once per ROI × timepoint combination.** Supported ROIs: `lh_mOTS_words`, `lh_pOTS_words`, `lh_OTS_limbs` (and `_odd` split-half variants). Timepoints: `emoji1` (before first grade), `emoji2` (after first grade).

Output: one `.mat` file per ROI × timepoint, e.g. `lh_mOTS_words_emoji1_betas.mat`, containing `betas_all`, `sems_all`, `betas_mean`, `sems_mean`, `conditionLabels`, and metadata.

