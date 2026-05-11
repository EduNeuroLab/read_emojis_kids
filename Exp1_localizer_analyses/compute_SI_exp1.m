%%% Calculate selectivity index (SI) for Exp 1 localizer
%
% Computes per-subject selectivity indices (SIs) for all 5 visual
% categories (words, limbs, faces, houses, objects) at both timepoints
% (before and after first grade), for a chosen ROI.
%
% SI formula: SI = ((1 + b_current) - (1 + b_other)) / ((1 + b_current) + (1 + b_other))
% where b_current = beta for the category of interest,
%       b_other   = mean beta across all other categories.
% SI ranges from -1 to +1; positive = stronger response to current category.
%
% Also computes the change in SI from loc1 to loc2 (loc2 - loc1) per category.
%
% Input:  .mat files from extract_betas_exp1.m (one per timepoint per ROI)
% Output: one .mat file per category x timepoint, saved to outputDir
%
% Run once per ROI — change Roi in USER SETTINGS below.

%% USER SETTINGS
Roi     = 'lh_mOTS_words';  % change only this: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing beta .mat files from extract_betas_exp1.m
baseDir = '/path/to/data/results/betas/exp1';

% Directory where SI .mat files will be saved
outputDir = '/path/to/data/results/selectivity_indices/exp1';

%% Load betas for both timepoints
% Files produced by extract_betas_exp1.m; contain betas_all (subjects x 10 conditions)
betas_loc1 = load(fullfile(baseDir, sprintf('%s_loc1_betas.mat', Roi)));
betas_loc1 = betas_loc1.betas_all;

betas_loc2 = load(fullfile(baseDir, sprintf('%s_loc2_betas.mat', Roi)));
betas_loc2 = betas_loc2.betas_all;

%% Average grayscale and colored versions per category, take absolute value
% Columns: 1-2=words, 3-4=limbs, 5-6=faces, 7-8=houses, 9-10=objects
% Absolute value taken because some betas can be slightly negative due to
% regularization, and SI formula assumes positive signal magnitudes

% Timepoint 1 (before first grade)
betas_words_loc1   = abs(mean(betas_loc1(:, [1, 2]),    2));
betas_limbs_loc1   = abs(mean(betas_loc1(:, [3, 4]),    2));
betas_faces_loc1   = abs(mean(betas_loc1(:, [5, 6]),    2));
betas_houses_loc1  = abs(mean(betas_loc1(:, [7, 8]),    2));
betas_objects_loc1 = abs(mean(betas_loc1(:, [9, 10]),   2));

% Timepoint 2 (after first grade)
betas_words_loc2   = abs(mean(betas_loc2(:, [1, 2]),    2));
betas_limbs_loc2   = abs(mean(betas_loc2(:, [3, 4]),    2));
betas_faces_loc2   = abs(mean(betas_loc2(:, [5, 6]),    2));
betas_houses_loc2  = abs(mean(betas_loc2(:, [7, 8]),    2));
betas_objects_loc2 = abs(mean(betas_loc2(:, [9, 10]),   2));

%% Compute selectivity indices — each category vs. all others
% For each category, b_other is the mean across all remaining conditions
% (both grayscale and colored versions of the other 4 categories)

% ----- WORDS -----
betas_no_words_loc1  = mean(betas_loc1(:, [3, 4, 5, 6, 7, 8, 9, 10]), 2);
SI_words_vs_all_loc1 = ((1+betas_words_loc1) - (1+betas_no_words_loc1)) ./ ((1+betas_words_loc1) + (1+betas_no_words_loc1))
betas_no_words_loc2  = mean(betas_loc2(:, [3, 4, 5, 6, 7, 8, 9, 10]), 2);
SI_words_vs_all_loc2 = ((1+betas_words_loc2) - (1+betas_no_words_loc2)) ./ ((1+betas_words_loc2) + (1+betas_no_words_loc2))

SI_words_loc2_vs_loc1 = SI_words_vs_all_loc2 - SI_words_vs_all_loc1;  % change from t1 to t2

% ----- LIMBS -----
betas_no_limbs_loc1  = mean(betas_loc1(:, [1, 2, 5, 6, 7, 8, 9, 10]), 2);
SI_limbs_vs_all_loc1 = ((1 + betas_limbs_loc1) - (1 + betas_no_limbs_loc1)) ./ ((1 + betas_limbs_loc1) + (1 + betas_no_limbs_loc1))
betas_no_limbs_loc2  = mean(betas_loc2(:, [1, 2, 5, 6, 7, 8, 9, 10]), 2);
SI_limbs_vs_all_loc2 = ((1 + betas_limbs_loc2) - (1 + betas_no_limbs_loc2)) ./ ((1 + betas_limbs_loc2) + (1 + betas_no_limbs_loc2))

SI_limbs_loc2_vs_loc1 = SI_limbs_vs_all_loc2 - SI_limbs_vs_all_loc1;  % change from t1 to t2

% ----- FACES -----
betas_no_faces_loc1  = mean(betas_loc1(:, [1, 2, 3, 4, 7, 8, 9, 10]), 2);
SI_faces_vs_all_loc1 = ((1 + betas_faces_loc1) - (1 + betas_no_faces_loc1)) ./ ...
                       ((1 + betas_faces_loc1) + (1 + betas_no_faces_loc1))
betas_no_faces_loc2  = mean(betas_loc2(:, [1, 2, 3, 4, 7, 8, 9, 10]), 2);
SI_faces_vs_all_loc2 = ((1 + betas_faces_loc2) - (1 + betas_no_faces_loc2)) ./ ...
                       ((1 + betas_faces_loc2) + (1 + betas_no_faces_loc2))

SI_faces_loc2_vs_loc1 = SI_faces_vs_all_loc2 - SI_faces_vs_all_loc1;  % change from t1 to t2

% ----- HOUSES -----
betas_no_houses_loc1  = mean(betas_loc1(:, [1, 2, 3, 4, 5, 6, 9, 10]), 2);
SI_houses_vs_all_loc1 = ((1 + betas_houses_loc1) - (1 + betas_no_houses_loc1)) ./ ...
                        ((1 + betas_houses_loc1) + (1 + betas_no_houses_loc1))
betas_no_houses_loc2  = mean(betas_loc2(:, [1, 2, 3, 4, 5, 6, 9, 10]), 2);
SI_houses_vs_all_loc2 = ((1 + betas_houses_loc2) - (1 + betas_no_houses_loc2)) ./ ...
                        ((1 + betas_houses_loc2) + (1 + betas_no_houses_loc2))

SI_houses_loc2_vs_loc1 = SI_houses_vs_all_loc2 - SI_houses_vs_all_loc1;  % change from t1 to t2

% ----- OBJECTS -----
betas_no_objects_loc1  = mean(betas_loc1(:, [1, 2, 3, 4, 5, 6, 7, 8]), 2);
SI_objects_vs_all_loc1 = ((1 + betas_objects_loc1) - (1 + betas_no_objects_loc1)) ./ ...
                         ((1 + betas_objects_loc1) + (1 + betas_no_objects_loc1))
betas_no_objects_loc2  = mean(betas_loc2(:, [1, 2, 3, 4, 5, 6, 7, 8]), 2);
SI_objects_vs_all_loc2 = ((1 + betas_objects_loc2) - (1 + betas_no_objects_loc2)) ./ ...
                         ((1 + betas_objects_loc2) + (1 + betas_no_objects_loc2))

SI_objects_loc2_vs_loc1 = SI_objects_vs_all_loc2 - SI_objects_vs_all_loc1;  % change from t1 to t2

% Assemble full data matrix for convenience (subjects x 10 SI values)
% Column order: W1,W2, L1,L2, F1,F2, H1,H2, O1,O2
data = [SI_words_vs_all_loc1,  SI_words_vs_all_loc2,  SI_limbs_vs_all_loc1,  SI_limbs_vs_all_loc2, ...
        SI_faces_vs_all_loc1,  SI_faces_vs_all_loc2,  SI_houses_vs_all_loc1, SI_houses_vs_all_loc2, ...
        SI_objects_vs_all_loc1, SI_objects_vs_all_loc2]

%% Save SI results — one .mat file per category x timepoint
if ~exist(outputDir, 'dir'); mkdir(outputDir); end

% --- WORDS ---
outputFile = fullfile(outputDir, sprintf('%s_SI_words_vs_all_loc1.mat', Roi));
save(outputFile, 'SI_words_vs_all_loc1');
fprintf('Saved: %s\n', outputFile);

outputFile = fullfile(outputDir, sprintf('%s_SI_words_vs_all_loc2.mat', Roi));
save(outputFile, 'SI_words_vs_all_loc2');
fprintf('Saved: %s\n', outputFile);

% --- LIMBS ---
outputFile = fullfile(outputDir, sprintf('%s_SI_limbs_vs_all_loc1.mat', Roi));
save(outputFile, 'SI_limbs_vs_all_loc1');
fprintf('Saved: %s\n', outputFile);

outputFile = fullfile(outputDir, sprintf('%s_SI_limbs_vs_all_loc2.mat', Roi));
save(outputFile, 'SI_limbs_vs_all_loc2');
fprintf('Saved: %s\n', outputFile);

% --- FACES ---
outputFile = fullfile(outputDir, sprintf('%s_SI_faces_vs_all_loc1.mat', Roi));
save(outputFile, 'SI_faces_vs_all_loc1');
fprintf('Saved: %s\n', outputFile);

outputFile = fullfile(outputDir, sprintf('%s_SI_faces_vs_all_loc2.mat', Roi));
save(outputFile, 'SI_faces_vs_all_loc2');
fprintf('Saved: %s\n', outputFile);

% --- HOUSES ---
outputFile = fullfile(outputDir, sprintf('%s_SI_houses_vs_all_loc1.mat', Roi));
save(outputFile, 'SI_houses_vs_all_loc1');
fprintf('Saved: %s\n', outputFile);

outputFile = fullfile(outputDir, sprintf('%s_SI_houses_vs_all_loc2.mat', Roi));
save(outputFile, 'SI_houses_vs_all_loc2');
fprintf('Saved: %s\n', outputFile);

% --- OBJECTS ---
outputFile = fullfile(outputDir, sprintf('%s_SI_objects_vs_all_loc1.mat', Roi));
save(outputFile, 'SI_objects_vs_all_loc1');
fprintf('Saved: %s\n', outputFile);

outputFile = fullfile(outputDir, sprintf('%s_SI_objects_vs_all_loc2.mat', Roi));
save(outputFile, 'SI_objects_vs_all_loc2');
fprintf('Saved: %s\n', outputFile);
