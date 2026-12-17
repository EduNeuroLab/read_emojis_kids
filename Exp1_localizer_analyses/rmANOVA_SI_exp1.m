%%% rmANOVA on Selectivity Indices (SIs) — Experiment 1 localizer
%
% Loads per-subject SIs (from compute_SI_exp1.m) for all 5 visual
% categories at both timepoints and runs a repeated-measures ANOVA with
% factors: time (loc1/loc2) x category (words/limbs/faces/houses/objects).
%
% Post-hoc Tukey-Kramer comparisons are run depending on significant effects.
%
% Run once per ROI — change roiName in USER SETTINGS below.

%% USER SETTINGS
% Directory containing SI .mat files from compute_SI_exp1.m
baseDir = '/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/newPreprocPipeline/alexiaCode/upload_clean_code/forgithub/data';

% ROI to analyse
roiName = 'lh_mOTS_words';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

%% Load SIs for all categories and both timepoints
% Loops over all category x timepoint combinations and loads the
% corresponding .mat file into a struct SI.category.timepoint
categories = {'words','limbs','faces','houses','objects'};
timepoints = {'loc1','loc2'};

SI = struct();
for c = 1:length(categories)
    for t = 1:length(timepoints)
        varName  = sprintf('SI_%s_vs_all_%s', categories{c}, timepoints{t});
        fileName = sprintf('%s_%s.mat', roiName, varName);
        tmp = load(fullfile(baseDir, fileName));
        SI.(categories{c}).(timepoints{t}) = tmp.(varName);
    end
end

%% Group means per category x timepoint (for quick inspection)
mean_words_loc1   = mean(SI.words.loc1);
mean_words_loc2   = mean(SI.words.loc2);
mean_limbs_loc1   = mean(SI.limbs.loc1);
mean_limbs_loc2   = mean(SI.limbs.loc2);
mean_faces_loc1   = mean(SI.faces.loc1);
mean_faces_loc2   = mean(SI.faces.loc2);
mean_houses_loc1  = mean(SI.houses.loc1);
mean_houses_loc2  = mean(SI.houses.loc2);
mean_objects_loc1 = mean(SI.objects.loc1);
mean_objects_loc2 = mean(SI.objects.loc2);

%% Assemble data matrix (subjects x 10 conditions)
% Column order: W1,W2, L1,L2, F1,F2, H1,H2, O1,O2
% (1=before first grade / loc1, 2=after first grade / loc2)
data = [ ...
    SI.words.loc1(:),   SI.words.loc2(:), ...
    SI.limbs.loc1(:),   SI.limbs.loc2(:), ...
    SI.faces.loc1(:),   SI.faces.loc2(:), ...
    SI.houses.loc1(:),  SI.houses.loc2(:), ...
    SI.objects.loc1(:), SI.objects.loc2(:) ...
    ];

%% rmANOVA: time x category
% Within-subject factors:
%   time     : 1=loc1 (before first grade), 2=loc2 (after first grade)
%   category : 1=words, 2=limbs, 3=faces, 4=houses, 5=objects
table_for_rmANOVA = array2table(data, ...
    'VariableNames', {'W1','W2','L1','L2','F1','F2','H1','H2','O1','O2'});

WithinDesign = table([1 2 1 2 1 2 1 2 1 2]', [1 1 2 2 3 3 4 4 5 5]', ...
    'VariableNames', {'time','category'});
WithinDesign.category = categorical(WithinDesign.category);
WithinDesign.time     = categorical(WithinDesign.time);

rm = fitrm(table_for_rmANOVA, 'W1,W2,L1,L2,F1,F2,H1,H2,O1,O2~1', 'WithinDesign', WithinDesign);
ranovatable = ranova(rm, 'WithinModel', 'time*category')
disp(ranovatable)

%% Post-hoc comparisons (Tukey-Kramer)
multcompare(rm, 'time',     'by', 'category', 'ComparisonType', 'tukey-kramer')
multcompare(rm, 'category', 'by', 'time',     'ComparisonType', 'tukey-kramer')
multcompare(rm, 'category',                   'ComparisonType', 'tukey-kramer')
