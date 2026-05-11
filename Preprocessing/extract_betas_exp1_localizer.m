%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% extract_betas_exp1.m
%
% Extracts GLM beta coefficients and standard error of the mean (SEM) from
% Experiment 1 (visual category localizer) for all subjects, for a
% specified ROI and timepoint.
%
% Experiment 1 visual categories (10 conditions):
%   1 = words (grayscale)      2 = words (colored)
%   3 = limbs (grayscale)      4 = limbs (colored)
%   5 = faces (grayscale)      6 = faces (colored)
%   7 = houses (grayscale)     8 = houses (colored)
%   9 = objects (grayscale)   10 = objects (colored)
%
% For each category, betas from the grayscale and colored versions are
% averaged to give one beta per category per subject.
%
% ROIs available (define one at a time via roiList):
%   lh_mOTS_words      lh_mOTS_words_odd
%   lh_pOTS_words      lh_pOTS_words_odd
%   lh_OTS_limbs       lh_OTS_limbs_odd
%   (odd = defined from odd runs only, for split-half analyses)
%
% Timepoints:
%   loc1 = before first grade (ses-02)
%   loc2 = after first grade  (ses-04)
%
% Output:
%   One .mat file per ROI × timepoint combination, saved to outputDir.
%   Each file contains: betas_all, sems_all (subjects × categories),
%   betas_mean, sems_mean (group averages), subjects, sessions, roiName.
%
% Usage:
%   1. Set USER SETTINGS below (paths, subjects, sessions, ROI, timepoint).
%   2. Run the script — it loops over subjects automatically.
%   3. Repeat for each ROI and timepoint you need.
%
% Dependencies:
%   - mrVista toolbox (https://github.com/vistalab/vistasoft)
%
% Authors: Alexia Dalski, Mareike Grotheer lab, Philipps-Universität Marburg
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clear all
close all

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% USER SETTINGS — edit this section for each ROI / timepoint
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Paths ---
% Root directory containing subject data folders
dataDir = '/path/to/data';

% FreeSurfer subjects directory
fsDir = '/path/to/freesurfer/subjects';

% Directory where extracted betas will be saved
outputDir = fullfile(dataDir, 'results', 'betas', 'exp1');

% --- Timepoint ---
% Set to 'loc1' (before first grade) or 'loc2' (after first grade).
% This controls which session label is used and the output filename suffix.
timepoint = 'loc1';   % OPTIONS: 'loc1' | 'loc2'

% --- ROI ---
% Name of the ROI to extract betas from. Run the script once per ROI.
% ROI .mat files must already exist in each subject's 3DAnatomy/ROIs/ folder.
% OPTIONS: 'lh_mOTS_words' | 'lh_mOTS_words_odd'
%          'lh_pOTS_words' | 'lh_pOTS_words_odd'
%          'lh_OTS_limbs'  | 'lh_OTS_limbs_odd'
roiName = 'lh_mOTS_words_odd';

% --- GLM scan group ---
% Which mrVista scan group to use for beta extraction.
% 5 = all runs GLM (default); adjust if using odd/even split GLM.
glmScanGroup = 5;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% SUBJECT AND SESSION LISTS
% subjects : subject-level folder names (anatomy + ROI files)
% sessions : session-level folder names (functional data)
% Each entry must correspond to the same participant (same index).
%
% ses-02 = before first grade (loc1)
% ses-04 = after first grade  (loc2)
% Some sessions have a 'FEB_25_' prefix due to a later scan date —
% keep these as-is to match the folder names on disk.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if strcmp(timepoint, 'loc1')
    % --- Before first grade ---
    subjects = {'sub-01_emoji', 'sub-02_emoji', 'sub-03_emoji', 'sub-05_emoji', ...
                'sub-06_emoji', 'sub-07_emoji', 'sub-08_emoji', 'sub-09_emoji', ...
                'sub-13_emoji', 'sub-14_emoji', 'sub-15_emoji', ...
                'sub-16_emoji', 'sub-17_emoji', ...
                'sub-19_emoji'};

    sessions = {'sub-01_loc_ses-02', 'sub-02_loc_ses-02', 'sub-03_loc_ses-02', 'sub-05_loc_ses-02', ...
                'sub-06_loc_ses-02', 'sub-07_loc_ses-02', 'sub-08_loc_ses-02', 'sub-09_loc_ses-02', ...
                'sub-13_loc_ses-02', 'sub-14_loc_ses-02', 'sub-15_loc_ses-02', ...
                'sub-16_loc_ses-02', 'sub-17_loc_ses-02', ...
                'sub-19_loc_ses-02'};

elseif strcmp(timepoint, 'loc2')
    % --- After first grade ---
    % Note: subjects 08, 09, 16, 17, 18 were scanned in February 2025
    % (indicated by 'FEB_25_' prefix in the session folder name).
    subjects = {'sub-01_emoji', 'sub-02_emoji', 'sub-03_emoji', 'sub-05_emoji', ...
                'sub-06_emoji', 'sub-07_emoji', 'sub-08_emoji', 'sub-09_emoji', 'sub-12_emoji', ...
                'sub-13_emoji', 'sub-14_emoji', 'sub-15_emoji', ...
                'sub-16_emoji', 'sub-17_emoji', ...
                'sub-19_emoji'};

    sessions = {'sub-01_loc_ses-04', 'sub-02_loc_ses-04', 'sub-03_loc_ses-04', 'sub-05_loc_ses-04', ...
                'sub-06_loc_ses-04', 'sub-07_loc_ses-04', 'FEB_25_sub-08_loc_ses-04', 'FEB_25_sub-09_loc_ses-04', 'sub-12_loc_ses-04', ...
                'sub-13_loc_ses-04', 'sub-14_loc_ses-04', 'sub-15_loc_ses-04', ...
                'FEB_25_sub-16_loc_ses-04', 'FEB_25_sub-17_loc_ses-04', ...
                'sub-19_loc_ses-04'};
else
    error('Unknown timepoint "%s". Use ''loc1'' or ''loc2''.', timepoint)
end

nSubjects = length(subjects);
assert(length(sessions) == nSubjects, ...
    'subjects and sessions lists must have the same number of entries.')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% BETA EXTRACTION — loop over subjects
% For each subject, loads the ROI into mrVista, runs the GLM on the ROI
% time course, and extracts betas and SEMs for all 10 conditions.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Pre-allocate output matrices: rows = subjects, columns = 10 conditions
betas_all = NaN(nSubjects, 10);
sems_all  = NaN(nSubjects, 10);

for s = 1:nSubjects
    fprintf('\n--- Subject %d / %d: %s ---\n', s, nSubjects, subjects{s})

    sessionPath = fullfile(dataDir, subjects{s}, sessions{s});
    roiPath     = fullfile(dataDir, subjects{s}, sessions{s}, '3DAnatomy', 'ROIs', roiName);

    % Check that the session folder and ROI file exist before proceeding
    if ~exist(sessionPath, 'dir')
        warning('Session folder not found, skipping: %s', sessionPath)
        continue
    end
    if ~exist([roiPath '.mat'], 'file')
        warning('ROI file not found, skipping: %s.mat', roiPath)
        continue
    end

    cd(sessionPath)

    % Load the ROI into mrVista (glmScanGroup selects which GLM to use)
    hi = initHiddenInplane(glmScanGroup, 1, {roiName});

    % Extract the GLM time course for this ROI and apply the GLM
    tc_plotScans(hi, 1);
    tc_applyGlm;
    tc_dumpDataToWorkspace;

    % Retrieve the betas and SEMs from the GLM output (10 conditions)
    d = fig1Data;
    betas_all(s, :) = d.glm.betas(1:10);
    sems_all(s, :)  = d.glm.sems(1:10);

    close all
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% AVERAGE ACROSS GRAYSCALE AND COLORED VERSIONS
% Each visual category was presented in grayscale and colored versions.
% We average across both to obtain one beta and SEM per category.
%
% Condition pairing:
%   words   = mean(cond 1, cond 2)
%   limbs   = mean(cond 3, cond 4)
%   faces   = mean(cond 5, cond 6)
%   houses  = mean(cond 7, cond 8)
%   objects = mean(cond 9, cond 10)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Per-subject averages (subjects × 5 categories)
betas_avg = [ mean(betas_all(:, [1 2]), 2), ...   % words
              mean(betas_all(:, [3 4]), 2), ...   % limbs
              mean(betas_all(:, [5 6]), 2), ...   % faces
              mean(betas_all(:, [7 8]), 2), ...   % houses
              mean(betas_all(:, [9 10]), 2) ];    % objects

sems_avg  = [ mean(sems_all(:, [1 2]), 2), ...
              mean(sems_all(:, [3 4]), 2), ...
              mean(sems_all(:, [5 6]), 2), ...
              mean(sems_all(:, [7 8]), 2), ...
              mean(sems_all(:, [9 10]), 2) ];

% Group-level means (1 × 5)
betas_mean = mean(betas_avg, 1, 'omitnan');
sems_mean  = mean(sems_avg,  1, 'omitnan');

categoryLabels = {'words', 'limbs', 'faces', 'houses', 'objects'};

% Print group means to console for a quick sanity check
fprintf('\n--- Group mean betas (%s | %s) ---\n', roiName, timepoint)
for c = 1:5
    fprintf('  %s: %.4f (SEM: %.4f)\n', categoryLabels{c}, betas_mean(c), sems_mean(c))
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% SAVE OUTPUT
% Output filename convention: roiName_timepoint_betas.mat
% e.g. lh_mOTS_words_odd_loc1_betas.mat
%
% Saved variables:
%   betas_all    : [nSubjects × 10] raw betas (all 10 conditions)
%   sems_all     : [nSubjects × 10] raw SEMs
%   betas_avg    : [nSubjects × 5]  betas averaged across gray/color pairs
%   sems_avg     : [nSubjects × 5]  SEMs averaged across gray/color pairs
%   betas_mean   : [1 × 5]          group mean betas
%   sems_mean    : [1 × 5]          group mean SEMs
%   categoryLabels : cell array of category names {'words','limbs',...}
%   subjects     : cell array of subject IDs
%   sessions     : cell array of session IDs
%   roiName      : string, ROI used
%   timepoint    : string, 'loc1' or 'loc2'
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if ~exist(outputDir, 'dir')
    mkdir(outputDir)
end

outFilename = fullfile(outputDir, sprintf('%s_%s_betas.mat', roiName, timepoint));
save(outFilename, 'betas_all', 'sems_all', 'betas_avg', 'sems_avg', ...
                  'betas_mean', 'sems_mean', 'categoryLabels', ...
                  'subjects', 'sessions', 'roiName', 'timepoint')

fprintf('\nSaved: %s\n', outFilename)
