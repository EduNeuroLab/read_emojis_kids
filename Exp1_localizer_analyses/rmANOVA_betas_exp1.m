%%% rmANOVA on raw betas — Experiment 1 localizer
%
% Loads per-subject raw betas (from extract_betas_exp1.m) for both
% timepoints and runs a repeated-measures ANOVA with factors:
% time (loc1/loc2) x category (words/limbs/faces/houses/objects).
%
% Grayscale and colored versions of each category are averaged before
% entering the ANOVA, giving one beta per category per subject per timepoint.
%
% Post-hoc Tukey-Kramer comparisons are run depending on significant effects.
%
% Run once per ROI — change the load calls in USER SETTINGS below.

%% USER SETTINGS
% Directory containing beta .mat files from extract_betas_exp1.m
baseDir = '/path/to/data/results/betas/exp1';

% Load betas for both timepoints
% Update filenames to match the ROI you want to analyse:
%   lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs  (and _odd variants)
%
% Note: the _odd suffix is used when ROIs were defined on odd runs only
% (split-half approach to avoid circularity — see paper methods).
betas_pre  = load(fullfile(baseDir, 'lh_mOTS_words_loc1_betas.mat'));
betas_pre  = betas_pre.betas_all;

betas_post = load(fullfile(baseDir, 'lh_mOTS_words_odd_loc2_betas.mat'));
betas_post = betas_post.betas_all;

%% Average grayscale and colored versions per category, concatenate timepoints
% betas_pre and betas_post are each [subjects x 10]:
%   cols 1-2=words, 3-4=limbs, 5-6=faces, 7-8=houses, 9-10=objects
% After concatenation, all_betas is [subjects x 20]:
%   cols 1-10 = loc1 conditions, cols 11-20 = loc2 conditions
all_betas = [betas_pre, betas_post];

% Average grayscale/colored pairs → [subjects x 10]
% Columns: Words_t1, Limbs_t1, Faces_t1, Houses_t1, Objects_t1,
%          Words_t2, Limbs_t2, Faces_t2, Houses_t2, Objects_t2
merged_betas = [(all_betas(:,1)  + all_betas(:,2))  / 2, ...  % words   t1
                (all_betas(:,3)  + all_betas(:,4))  / 2, ...  % limbs   t1
                (all_betas(:,5)  + all_betas(:,6))  / 2, ...  % faces   t1
                (all_betas(:,7)  + all_betas(:,8))  / 2, ...  % houses  t1
                (all_betas(:,9)  + all_betas(:,10)) / 2, ...  % objects t1
                (all_betas(:,11) + all_betas(:,12)) / 2, ...  % words   t2
                (all_betas(:,13) + all_betas(:,14)) / 2, ...  % limbs   t2
                (all_betas(:,15) + all_betas(:,16)) / 2, ...  % faces   t2
                (all_betas(:,17) + all_betas(:,18)) / 2, ...  % houses  t2
                (all_betas(:,19) + all_betas(:,20)) / 2];     % objects t2

%% rmANOVA: time x category
% Within-subject factors:
%   time     : 1=loc1 (before first grade), 2=loc2 (after first grade)
%   category : 1=words, 2=limbs, 3=faces, 4=houses, 5=objects
table_for_rmANOVA = array2table(merged_betas, ...
    'VariableNames', {'Words_t1','Limbs_t1','Faces_t1','House_t1','Objec_t1', ...
                      'Words_t2','Limbs_t2','Faces_t2','House_t2','Objec_t2'});

WithinDesign = table([1 1 1 1 1 2 2 2 2 2]', [1 2 3 4 5 1 2 3 4 5]', ...
    'VariableNames', {'time','category'});
WithinDesign.category = categorical(WithinDesign.category);
WithinDesign.time     = categorical(WithinDesign.time);

rm = fitrm(table_for_rmANOVA, ...
    'Words_t1,Limbs_t1,Faces_t1,House_t1,Objec_t1,Words_t2,Limbs_t2,Faces_t2,House_t2,Objec_t2~1', ...
    'WithinDesign', WithinDesign);
ranovatable = ranova(rm, 'WithinModel', 'time*category')
disp(ranovatable)

%% Group means per condition (for quick inspection)
data     = mean(merged_betas);
varNames = {'Words_t1','Limbs_t1','Faces_t1','House_t1','Objec_t1', ...
            'Words_t2','Limbs_t2','Faces_t2','House_t2','Objec_t2'};
T = array2table(data, 'VariableNames', varNames)

%% Post-hoc comparisons (Tukey-Kramer)
multcompare(rm, 'time',     'by', 'category', 'ComparisonType', 'tukey-kramer')
multcompare(rm, 'category', 'by', 'time',     'ComparisonType', 'tukey-kramer')
multcompare(rm, 'category',                   'ComparisonType', 'tukey-kramer')
