%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% extract_betas_exp2.m
%
% Extracts GLM beta coefficients and standard error of the mean (SEM) from
% Experiment 2 (symbolic language / emoji task) for all subjects, for a
% specified ROI and timepoint.
%
% Experiment 2 conditions (betas 4–7):
%   4 = language task, matching pair    (meaningful compound noun, e.g. TREE+HOUSE)
%   5 = language task, mismatching pair (meaningless compound noun, e.g. HOUSE+TREE)
%   6 = color task, matching pair       (same color hue)
%   7 = color task, mismatching pair    (different color hue)
%
% ROIs available (define one at a time via roiName):
%   lh_mOTS_words      lh_mOTS_words_odd
%   lh_pOTS_words      lh_pOTS_words_odd
%   lh_OTS_limbs       lh_OTS_limbs_odd
%   (odd = defined from odd runs only, for split-half analyses)
%
% Timepoints:
%   emoji1 = before first grade (ses-01)
%   emoji2 = after first grade  (ses-03)
%
% Output:
%   One .mat file per ROI × timepoint combination, saved to outputDir.
%   Each file contains: betas_all, sems_all (subjects × 4 conditions),
%   betas_mean, sems_mean (group averages), conditionLabels,
%   subjects, sessions, roiName, timepoint.
%
% Usage:
%   1. Set USER SETTINGS below (paths, roiName, timepoint).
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

% Directory where extracted betas will be saved
outputDir = fullfile(dataDir, 'results', 'betas', 'exp2');

% --- Timepoint ---
% Set to 'emoji1' (before first grade) or 'emoji2' (after first grade).
% This controls which session label is used and the output filename suffix.
timepoint = 'emoji1';   % OPTIONS: 'emoji1' | 'emoji2'

% --- ROI ---
% Name of the ROI to extract betas from. Run the script once per ROI.
% ROI .mat files must already exist in each subject's 3DAnatomy/ROIs/ folder.
% OPTIONS: 'lh_mOTS_words' | 'lh_mOTS_words_odd'
%          'lh_pOTS_words' | 'lh_pOTS_words_odd'
%          'lh_OTS_limbs'  | 'lh_OTS_limbs_odd'
roiName = 'lh_mOTS_words';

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
% ses-01 = before first grade (emoji1)
% ses-03 = after first grade  (emoji2)
%
% Note: not all subjects have data at both timepoints, and the subject
% lists differ slightly between timepoints. The lists below reflect the
% final QC-passed datasets used in the paper.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if strcmp(timepoint, 'emoji1')
    % --- Before first grade (ses-01) ---
    subjects = {'sub-01_emoji', 'sub-02_emoji', 'sub-03_emoji', 'sub-04_emoji', ...
                'sub-05_emoji', 'sub-06_emoji', 'sub-07_emoji', 'sub-08_emoji', ...
                'sub-09_emoji', 'sub-12_emoji', 'sub-14_emoji', ...
                'sub-15_emoji', 'sub-16_emoji', 'sub-17_emoji', 'sub-18_emoji', 'sub-19_emoji'};

    sessions = {'sub-01_emoji_ses-01', 'sub-02_emoji_ses-01', 'sub-03_emoji_ses-01', 'sub-04_emoji_ses-01', ...
                'sub-05_emoji_ses-01', 'sub-06_emoji_ses-01', 'sub-07_emoji_ses-01', 'sub-08_emoji_ses-01', ...
                'sub-09_emoji_ses-01', 'sub-12_emoji_ses-01', 'sub-14_emoji_ses-01', ...
                'sub-15_emoji_ses-01', 'sub-16_emoji_ses-01', 'sub-17_emoji_ses-01', 'sub-18_emoji_ses-01', 'sub-19_emoji_ses-01'};

elseif strcmp(timepoint, 'emoji2')
    % --- After first grade (ses-03) ---
    subjects = {'sub-01_emoji', 'sub-02_emoji', 'sub-03_emoji', 'sub-04_emoji', ...
                'sub-05_emoji', 'sub-06_emoji', 'sub-07_emoji', 'sub-08_emoji', ...
                'sub-09_emoji', 'sub-12_emoji', 'sub-14_emoji', ...
                'sub-15_emoji', 'sub-16_emoji', 'sub-17_emoji', 'sub-18_emoji', 'sub-19_emoji'};

    sessions = {'sub-01_emoji_ses-03', 'sub-02_emoji_ses-03', 'sub-03_emoji_ses-03', 'sub-04_emoji_ses-03', ...
                'sub-05_emoji_ses-03', 'sub-06_emoji_ses-03', 'sub-07_emoji_ses-03', 'sub-08_emoji_ses-03', ...
                'sub-09_emoji_ses-03', 'sub-12_emoji_ses-03', 'sub-14_emoji_ses-03', ...
                'sub-15_emoji_ses-03', 'sub-16_emoji_ses-03', 'sub-17_emoji_ses-03', 'sub-18_emoji_ses-03', 'sub-19_emoji_ses-03'};
else
    error('Unknown timepoint "%s". Use ''emoji1'' or ''emoji2''.', timepoint)
end

nSubjects = length(subjects);
assert(length(sessions) == nSubjects, ...
    'subjects and sessions lists must have the same number of entries.')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% BETA EXTRACTION — loop over subjects
% For each subject, loads the ROI into mrVista, runs the GLM on the ROI
% time course, and extracts betas and SEMs for the 4 Exp 2 conditions
% (conditions 4–7 in the GLM; conditions 1–3 are not used here).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Condition labels for reference
conditionLabels = {'language_match', 'language_mismatch', 'color_match', 'color_mismatch'};

% Pre-allocate: rows = subjects, columns = 4 conditions
betas_all = NaN(nSubjects, 4);
sems_all  = NaN(nSubjects, 4);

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

    % Load the ROI and extract GLM betas for this subject
    hi = initHiddenInplane(glmScanGroup, 1, {roiName});
    tc_plotScans(hi, 1);
    tc_applyGlm;
    tc_dumpDataToWorkspace;

    % Pull betas/SEMs for conditions 4–7 (Exp 2 conditions)
    % Conditions 1–3 in the GLM correspond to baseline/other regressors
    d = fig1Data;
    betas_all(s, :) = d.glm.betas(4:7);
    sems_all(s, :)  = d.glm.sems(4:7);

    close all
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% GROUP-LEVEL AVERAGES
% Compute mean betas and SEMs across subjects for a quick sanity check.
% Individual subject data (betas_all, sems_all) are what feed into the
% rmANOVA and selectivity index scripts downstream.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

betas_mean = mean(betas_all, 1, 'omitnan');   % [1 × 4]
sems_mean  = mean(sems_all,  1, 'omitnan');

% Print to console
fprintf('\n--- Group mean betas (%s | %s) ---\n', roiName, timepoint)
for c = 1:4
    fprintf('  %s: %.4f (SEM: %.4f)\n', conditionLabels{c}, betas_mean(c), sems_mean(c))
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% SAVE OUTPUT
% Output filename convention: roiName_timepoint_betas.mat
% e.g. lh_mOTS_words_emoji1_betas.mat
%
% Saved variables:
%   betas_all      : [nSubjects × 4]  per-subject betas (all 4 conditions)
%   sems_all       : [nSubjects × 4]  per-subject SEMs
%   betas_mean     : [1 × 4]          group mean betas
%   sems_mean      : [1 × 4]          group mean SEMs
%   conditionLabels: cell array {'language_match','language_mismatch',
%                                'color_match','color_mismatch'}
%   subjects       : cell array of subject IDs used
%   sessions       : cell array of session IDs used
%   roiName        : string, ROI used
%   timepoint      : string, 'emoji1' or 'emoji2'
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if ~exist(outputDir, 'dir')
    mkdir(outputDir)
end

outFilename = fullfile(outputDir, sprintf('%s_%s_betas.mat', roiName, timepoint));
save(outFilename, 'betas_all', 'sems_all', 'betas_mean', 'sems_mean', ...
                  'conditionLabels', 'subjects', 'sessions', 'roiName', 'timepoint')

fprintf('\nSaved: %s\n', outFilename)
