%%% Dice coefficients between ROIs vs chance — Experiment 2 (symbolic language / emoji task)
%
% Quantifies the spatial overlap between pairs of ROIs in each subject with
% the Dice coefficient (DC), estimates the DC expected by chance from
% simulated disk-shaped ROIs, and tests whether the observed DC exceeds
% chance (delta DC = observed DC - chance DC; one-tailed t-test against 0).
%
% Labels: words = word-selective, lingu = language task,
%         limbs = limb-selective, faces = face-selective;
%         t1 = before, t2 = after first grade
%         (lh_OTS_limbs, lh_mFus_faces and lh_pFus_faces are the t2 ROIs)
%
% Input:  mrVista ROI .mat files in <subject>/<session>/3DAnatomy/ROIs
% Output: <base ROI>_overlap_Dice_results.mat (one per base ROI)
%         dice_per_subject.csv, dice_group_stats.csv (all base ROIs)
%
% Requires dice_coeff_chance.m and the Statistics and Machine Learning Toolbox.
% The overlap is computed directly from the ROI coordinates, so no saved
% overlap ROIs are needed. Subjects missing an ROI are excluded from the
% comparisons that involve it.

clear;
close all;
clc;

%% USER SETTINGS
% Directory containing the subject folders
baseDir = 'path/to/your/data';

% Directory where results will be saved
outDir = 'path/to/your/results/output_DC';

% Subject folders and matching localizer sessions (same order)
subjects = { ...
    'sub-01_emoji', 'sub-02_emoji', 'sub-03_emoji', ...
    'sub-04_emoji', 'sub-05_emoji', 'sub-06_emoji', ...
    'sub-07_emoji', 'sub-08_emoji', 'sub-09_emoji', ...
    'sub-12_emoji', 'sub-13_emoji', 'sub-14_emoji', ...
    'sub-15_emoji', 'sub-16_emoji', 'sub-17_emoji', ...
    'sub-18_emoji', 'sub-19_emoji'};
sessions = { ...
    'sub-01_loc_ses-04', 'sub-02_loc_ses-04', 'sub-03_loc_ses-04', ...
    'FEB_25_sub-04_loc_ses-04', 'sub-05_loc_ses-04', 'sub-06_loc_ses-04', ...
    'sub-07_loc_ses-04', 'FEB_25_sub-08_loc_ses-04', 'FEB_25_sub-09_loc_ses-04', ...
    'sub-12_loc_ses-04', 'sub-13_loc_ses-04', 'sub-14_loc_ses-04', ...
    'sub-15_loc_ses-04', 'FEB_25_sub-16_loc_ses-04', 'FEB_25_sub-17_loc_ses-04', ...
    'FEB_25_sub-18_loc_ses-04', 'sub-19_loc_ses-04'};

assert(numel(subjects) == numel(sessions), ...
    'There must be one session entry per subject.');

% Anatomical ROI whose size defines the search space for chance overlap
anatROI = 'lh_VTC';

%% Define comparisons
% One block per base ROI. Each row: comparison ROI, label for plots/tables
analyses = struct('base', {}, 'pairs', {});

analyses(end+1).base = 'lh_mOTS_words';
analyses(end).pairs = {
    'lh_pOTS_words',    'pOTS words'
    'lh_mOTS_lingu_t1', 'mOTS lingu t1'
    'lh_mOTS_lingu_t2', 'mOTS lingu t2'
    'lh_mOTS_limbs_t1', 'OTS limbs t1'
    'lh_OTS_limbs',     'OTS limbs t2'
    'lh_mFus_faces_t1', 'mFus faces t1'
    'lh_mFus_faces',    'mFus faces t2'
};

analyses(end+1).base = 'lh_pOTS_words';
analyses(end).pairs = {
    'lh_mOTS_words',    'mOTS words'
    'lh_mOTS_lingu_t1', 'mOTS lingu t1'
    'lh_mOTS_lingu_t2', 'mOTS lingu t2'
    'lh_mOTS_limbs_t1', 'OTS limbs t1'
    'lh_OTS_limbs',     'OTS limbs t2'
    'lh_pFus_faces_t1', 'pFus faces t1'
    'lh_pFus_faces',    'pFus faces t2'
};

analyses(end+1).base = 'lh_mOTS_lingu_t1';
analyses(end).pairs = {
    'lh_mOTS_words',    'mOTS words'
    'lh_pOTS_words',    'pOTS words'
    'lh_mOTS_lingu_t2', 'mOTS lingu t2'
    'lh_mOTS_limbs_t1', 'OTS limbs t1'
    'lh_OTS_limbs',     'OTS limbs t2'
    'lh_mFus_faces_t1', 'mFus faces t1'
    'lh_mFus_faces',    'mFus faces t2'
};

analyses(end+1).base = 'lh_mOTS_lingu_t2';
analyses(end).pairs = {
    'lh_mOTS_words',    'mOTS words'
    'lh_pOTS_words',    'pOTS words'
    'lh_mOTS_lingu_t1', 'mOTS lingu t1'
    'lh_mOTS_limbs_t1', 'OTS limbs t1'
    'lh_OTS_limbs',     'OTS limbs t2'
    'lh_mFus_faces_t1', 'mFus faces t1'
    'lh_mFus_faces',    'mFus faces t2'
};

analyses(end+1).base = 'lh_mOTS_limbs_t1';
analyses(end).pairs = {
    'lh_OTS_limbs',     'OTS limbs t2'
};

%% Run the analysis for each base ROI
if ~exist(outDir, 'dir'); mkdir(outDir); end

nSubjects   = numel(subjects);
subjectRows = {};  % collects one row per subject x ROI pair
statsRows   = {};  % collects one row per ROI pair

for a = 1:numel(analyses)

    baseROIName = analyses(a).base;
    pairs       = analyses(a).pairs;
    nPairs      = size(pairs, 1);

    fprintf('\n=== Base ROI: %s ===\n', baseROIName);

    rng(1);  % make the chance simulations reproducible for each base ROI

    anatSize     = nan(nSubjects, 1);
    baseSize     = nan(nSubjects, 1);
    otherSize    = nan(nSubjects, nPairs);
    overlapSize  = nan(nSubjects, nPairs);
    diceObserved = nan(nSubjects, nPairs);
    diceChance   = nan(nSubjects, nPairs);

    %% Load ROIs and calculate observed Dice coefficients
    for s = 1:nSubjects
        roiDir = fullfile(baseDir, subjects{s}, sessions{s}, ...
                          '3DAnatomy', 'ROIs');

        anatFile = fullfile(roiDir, [anatROI '.mat']);
        baseFile = fullfile(roiDir, [baseROIName '.mat']);

        if ~isfile(anatFile) || ~isfile(baseFile)
            warning('Missing %s or %s for %s; skipping subject.', ...
                anatROI, baseROIName, subjects{s});
            continue
        end

        anatCoords = loadROICoords(anatFile);
        baseCoords = loadROICoords(baseFile);

        anatSize(s) = size(anatCoords, 1);
        baseSize(s) = size(baseCoords, 1);

        for p = 1:nPairs
            otherFile = fullfile(roiDir, [pairs{p, 1} '.mat']);

            if ~isfile(otherFile)
                warning('Missing %s for %s; skipping this comparison.', ...
                    pairs{p, 1}, subjects{s});
                continue
            end

            otherCoords = loadROICoords(otherFile);
            otherSize(s, p) = size(otherCoords, 1);

            % Voxels shared by both ROIs
            overlapSize(s, p) = ...
                size(intersect(baseCoords, otherCoords, 'rows'), 1);

            % DC = 2 * |A and B| / (|A| + |B|)
            denominator = baseSize(s) + otherSize(s, p);
            if denominator > 0
                diceObserved(s, p) = 2 * overlapSize(s, p) / denominator;
            end
        end
    end

    %% Estimate chance Dice for each subject and ROI pair
    % The search space is the mean size of the anatomical ROI across the
    % subjects included for this base ROI.
    meanAnatSize = mean(anatSize(isfinite(anatSize)));

    for s = 1:nSubjects
        for p = 1:nPairs
            if isfinite(baseSize(s)) && isfinite(otherSize(s, p)) && ...
                    isfinite(meanAnatSize)
                diceChance(s, p) = dice_coeff_chance( ...
                    meanAnatSize, baseSize(s), otherSize(s, p));
            end
        end
    end

    %% One-tailed t-tests: is delta DC (observed - chance) greater than 0?
    diceDelta = diceObserved - diceChance;
    results   = struct();

    for p = 1:nPairs
        valid    = isfinite(diceDelta(:, p));
        observed = diceObserved(valid, p);
        chance   = diceChance(valid, p);
        delta    = diceDelta(valid, p);
        n        = numel(delta);

        results(p).comparisonROI    = pairs{p, 1};
        results(p).label            = pairs{p, 2};
        results(p).n                = n;
        results(p).meanObservedDice = mean(observed);
        results(p).semObservedDice  = std(observed) / sqrt(n);
        results(p).meanChanceDice   = mean(chance);
        results(p).semChanceDice    = std(chance) / sqrt(n);
        results(p).meanDeltaDice    = mean(delta);
        results(p).semDeltaDice     = std(delta) / sqrt(n);
        results(p).h     = NaN;
        results(p).p     = NaN;
        results(p).ci    = [NaN NaN];
        results(p).tstat = NaN;
        results(p).df    = NaN;

        if n >= 2
            [h, pValue, ci, stats] = ttest(delta, 0, 'Tail', 'right');
            results(p).h     = h;
            results(p).p     = pValue;
            results(p).ci    = ci;
            results(p).tstat = stats.tstat;
            results(p).df    = stats.df;

            fprintf(['%s vs %s: n=%d, observed DC=%.4f, chance DC=%.4f, ' ...
                     't(%d)=%.3f, one-tailed p=%.6g\n'], ...
                baseROIName, pairs{p, 1}, n, mean(observed), ...
                mean(chance), stats.df, stats.tstat, pValue);
        else
            warning('Fewer than 2 valid subjects for %s vs %s; no t-test run.', ...
                baseROIName, pairs{p, 1});
        end

        % Collect rows for the summary tables
        statsRows(end+1, :) = {baseROIName, pairs{p, 1}, n, ...
            results(p).meanObservedDice, results(p).semObservedDice, ...
            results(p).meanChanceDice, results(p).semChanceDice, ...
            results(p).meanDeltaDice, results(p).semDeltaDice, ...
            results(p).tstat, results(p).df, results(p).p}; %#ok<SAGROW>

        for s = 1:nSubjects
            subjectRows(end+1, :) = {subjects{s}, baseROIName, pairs{p, 1}, ...
                baseSize(s), otherSize(s, p), overlapSize(s, p), ...
                100 * overlapSize(s, p) / baseSize(s), ...
                100 * overlapSize(s, p) / otherSize(s, p), ...
                diceObserved(s, p), diceChance(s, p), diceDelta(s, p)}; %#ok<SAGROW>
        end
    end

    %% Save results for this base ROI
    matFile = fullfile(outDir, ...
        [strrep(baseROIName, 'lh_', '') '_overlap_Dice_results.mat']);
    save(matFile, 'subjects', 'sessions', 'baseROIName', 'pairs', 'anatROI', ...
        'anatSize', 'baseSize', 'otherSize', 'overlapSize', ...
        'diceObserved', 'diceChance', 'diceDelta', 'results', 'meanAnatSize');
end

%% Save summary tables for all base ROIs
subjectTable = cell2table(subjectRows, 'VariableNames', { ...
    'Subject', 'BaseROI', 'ComparisonROI', ...
    'BaseVoxels', 'ComparisonVoxels', 'OverlapVoxels', ...
    'PercentOfBaseROI', 'PercentOfComparisonROI', ...
    'ObservedDC', 'ChanceDC', 'DeltaDC'});
writetable(subjectTable, fullfile(outDir, 'dice_per_subject.csv'));

statsTable = cell2table(statsRows, 'VariableNames', { ...
    'BaseROI', 'ComparisonROI', 'N', ...
    'MeanObservedDC', 'SemObservedDC', 'MeanChanceDC', 'SemChanceDC', ...
    'MeanDeltaDC', 'SemDeltaDC', 't', 'df', 'pOneTailed'});
writetable(statsTable, fullfile(outDir, 'dice_group_stats.csv'));

%% Helper function — loadROICoords
% Loads a mrVista ROI file and returns its unique voxels as N-by-3 coordinates.
function coords = loadROICoords(fileName)
    S = load(fileName);

    if ~isfield(S, 'ROI') || ~isstruct(S.ROI)
        error('File does not contain a struct variable named ROI: %s', ...
            fileName);
    end

    if ~isfield(S.ROI, 'coords')
        error('ROI struct has no coords field: %s', fileName);
    end

    if size(S.ROI.coords, 1) ~= 3
        error('Expected ROI.coords to be 3-by-N: %s', fileName);
    end

    coords = unique(double(S.ROI.coords'), 'rows');
end
