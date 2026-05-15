%%% rmANOVA on  betas — Experiment 2, separate timepoints
%
% Loads per-subject betas from Experiment 2 and runs two separate
% repeated-measures ANOVAs — one per timepoint — with within-subject factors:
%   task  : 1=language task, 2=color task
%   match : 1=matching pair, 2=mismatching pair
%
% This tests the task x match structure at each timepoint independently,
% rather than across both timepoints simultaneously (see rmANOVA_betas_emoji.m
% for the across-timepoints version).
%
% Post-hoc Tukey-Kramer comparisons run depending on significant effects.
%
% Run once per ROI — update filenames in USER SETTINGS below.

%% USER SETTINGS
% Directory containing beta .mat files from extract_betas_exp2.m
baseDir = 'path/to/your/data';

% define to match the ROI you want to analyse:
ROI = 'lh_mOTS_words'
%   lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs
betas_pre = load(fullfile(baseDir, [ROI '_responded_pre_4cond_betas.mat']));
betas_pre = betas_pre.betas_all;
betas_post = load(fullfile(baseDir, [ROI '_responded_post_4cond_betas.mat']));
betas_post = betas_post.betas_all;

%% rmANOVA for timepoint 1 (before first grade) — factors: task x match
% Conditions (columns of betas_pre):
%   1 = language match, 2 = language mismatch
%   3 = color match,    4 = color mismatch
table_for_rmANOVA = array2table(betas_pre, ...
    'VariableNames', {'Lingu1_match','Lingu1_mismatch','Color1_match','Color1_mismatch'});

WithinDesign = table([1 1 2 2]', [1 2 1 2]', 'VariableNames', {'task','match'});
WithinDesign.task  = categorical(WithinDesign.task);
WithinDesign.match = categorical(WithinDesign.match);

rm = fitrm(table_for_rmANOVA, 'Lingu1_match,Lingu1_mismatch,Color1_match,Color1_mismatch~1', ...
    'WithinDesign', WithinDesign);
ranovatable = ranova(rm, 'WithinModel', 'task*match')

%% rmANOVA for timepoint 2 (after first grade) — factors: task x match
table_for_rmANOVA = array2table(betas_post, ...
    'VariableNames', {'Lingu2_match','Lingu2_mismatch','Color2_match','Color2_mismatch'});

WithinDesign = table([1 1 2 2]', [1 2 1 2]', 'VariableNames', {'task','match'});
WithinDesign.task  = categorical(WithinDesign.task);
WithinDesign.match = categorical(WithinDesign.match);

rm = fitrm(table_for_rmANOVA, 'Lingu2_match,Lingu2_mismatch,Color2_match,Color2_mismatch~1', ...
    'WithinDesign', WithinDesign);
ranovatable = ranova(rm, 'WithinModel', 'task*match')

%% Post-hoc comparisons (Tukey-Kramer) — applied to the t2 model
multcompare(rm, 'task', 'ComparisonType', 'tukey-kramer')
