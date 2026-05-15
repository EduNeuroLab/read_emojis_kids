%%% Calculate selectivity index (SI) for Experiment 2 (symbolic language / emoji task)
%
% Computes per-subject SIs for the language vs. color task contrast at both
% timepoints (before and after first grade) for a chosen ROI.
%
% SI formula: SI = ((1 + b_language) - (1 + b_color)) / ((1 + b_language) + (1 + b_color))
% where b_language = mean beta across language task conditions (match + mismatch),
%       b_color    = mean beta across color task conditions (match + mismatch).
% SI > 0 = stronger response during language task than color task.
%
% Also computes the inverse (color_vs_lingu) for completeness.
%
% Input:  .mat files from extract_betas_exp2.m (one per timepoint)
% Output: one .mat file per timepoint, saved to outputDir
%
% Run once per ROI — change Roi in USER SETTINGS below.

%% USER SETTINGS
Roi     = 'lh_mOTS_words';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing beta .mat files from extract_betas_exp2.m
baseDir = '/path/to/your/data';

% Directory where SI .mat files will be saved
outputDir = '/path/to/data/results/selectivity_indices/exp2';

%% Load betas — timepoint 1 (before first grade)
% Conditions: 1=language match, 2=language mismatch, 3=color match, 4=color mismatch
betas_emoji_t1_file = fullfile(baseDir, sprintf('%s_responded_pre_4cond_betas.mat', Roi));
betas_emoji_t1      = load(betas_emoji_t1_file);
betas_emoji_t1      = betas_emoji_t1.betas_all;

% Average match and mismatch trials within each task
betas_read_t1  = mean(betas_emoji_t1(:, [1, 2]), 2);  % language task (cols 1-2)
betas_color_t1 = mean(betas_emoji_t1(:, [3, 4]), 2);  % color task    (cols 3-4)

% Compute SI: language vs. color
lingu_vs_color_emoji_t1 = ((1+betas_read_t1) - (1+betas_color_t1)) ./ ((1+betas_read_t1) + (1+betas_color_t1))
color_vs_lingu_emoji_t1 = ((1+betas_color_t1) - (1+betas_read_t1)) ./ ((1+betas_read_t1) + (1+betas_color_t1))

%% Load betas — timepoint 2 (after first grade)
betas_emoji_t2_file = fullfile(baseDir, sprintf('%s_responded_post_4cond_betas.mat', Roi));
betas_emoji_t2      = load(betas_emoji_t2_file);
betas_emoji_t2      = betas_emoji_t2.betas_all;

% Average match and mismatch trials within each task
betas_read_t2  = mean(betas_emoji_t2(:, [1, 2]), 2);  % language task (cols 1-2)
betas_color_t2 = mean(betas_emoji_t2(:, [3, 4]), 2);  % color task    (cols 3-4)

% Compute SI: language vs. color
lingu_vs_color_emoji_t2 = ((1+betas_read_t2) - (1+betas_color_t2)) ./ ((1+betas_read_t2) + (1+betas_color_t2))
color_vs_lingu_emoji_t2 = ((1+betas_color_t2) - (1+betas_read_t2)) ./ ((1+betas_read_t2) + (1+betas_color_t2))

%% Save SI results
if ~exist(outputDir, 'dir'); mkdir(outputDir); end

% Timepoint 1
outputFile = fullfile(outputDir, sprintf('%s_SI_lingu_vs_color_emoji_t1.mat', Roi));
save(outputFile, 'lingu_vs_color_emoji_t1');
fprintf('Saved: %s\n', outputFile);

% Timepoint 2
outputFile = fullfile(outputDir, sprintf('%s_SI_lingu_vs_color_emoji_t2.mat', Roi));
save(outputFile, 'lingu_vs_color_emoji_t2');
fprintf('Saved: %s\n', outputFile);
