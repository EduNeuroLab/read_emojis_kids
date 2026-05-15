%%% rmANOVA on raw betas — Experiment 2 (symbolic language / emoji task)
%
% Loads per-subject raw betas from Experiment 2 for both timepoints and
% runs a repeated-measures ANOVA with within-subject factors:
%   time : 1=before first grade (emoji1), 2=after first grade (emoji2)
%   task : 1=language task, 2=color task
%
% Match and mismatch trials are averaged within each task before the ANOVA.
%
% Post-hoc Tukey-Kramer comparisons run depending on significant effects.
%
% Run once per ROI — update the filenames in USER SETTINGS below.

%% USER SETTINGS
% Directory containing beta .mat files from extract_betas_exp2.m
baseDir = 'path/to/your/data/';

% define to match the ROI you want to analyse:
ROI = 'lh_mOTS_words'
%   lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs
betas_pre = load(fullfile(baseDir, [ROI '_responded_pre_4cond_betas.mat']));
betas_pre = betas_pre.betas_all;
betas_post = load(fullfile(baseDir, [ROI '_responded_post_4cond_betas.mat']));
betas_post = betas_post.betas_all;

%% Concatenate timepoints and average match/mismatch within each task
% betas_pre and betas_post are each [subjects x 4]:
%   col 1 = language match, col 2 = language mismatch
%   col 3 = color match,    col 4 = color mismatch
% After concatenation, all_betas is [subjects x 8]:
%   cols 1-4 = emoji1 conditions, cols 5-8 = emoji2 conditions
all_betas = [betas_pre, betas_post];

% Average match and mismatch within each task x timepoint → [subjects x 4]
% Columns: Lingu_1, Lingu_2, Color_1, Color_2
merged_betas = [(all_betas(:,1) + all_betas(:,2)) / 2, ...  % language t1
                (all_betas(:,5) + all_betas(:,6)) / 2, ...  % language t2
                (all_betas(:,3) + all_betas(:,4)) / 2, ...  % color t1
                (all_betas(:,7) + all_betas(:,8)) / 2];     % color t2

%% rmANOVA: time x task
table_for_rmANOVA = array2table(merged_betas, ...
    'VariableNames', {'Lingu_1','Lingu_2','Color_1','Color_2'});

WithinDesign = table([1 2 1 2]', [1 1 2 2]', 'VariableNames', {'time','task'});
WithinDesign.task = categorical(WithinDesign.task);
WithinDesign.time = categorical(WithinDesign.time);

rm = fitrm(table_for_rmANOVA, 'Lingu_1,Lingu_2,Color_1,Color_2~1', 'WithinDesign', WithinDesign);
ranovatable = ranova(rm, 'WithinModel', 'time*task')
disp(ranovatable)

%% Post-hoc comparisons (Tukey-Kramer)
multcompare(rm, 'task', 'by', 'time', 'ComparisonType', 'tukey-kramer')
