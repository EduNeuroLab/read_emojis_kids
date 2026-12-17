%%% Bar graph and ANOVA of Dice coefficients vs chance — Experiment 2 (symbolic language / emoji task)
%
% Plots the mean difference between observed and chance Dice coefficients
% (delta DC, +/- SEM) between a chosen base ROI and its comparison ROIs, and
% runs a repeated-measures ANOVA (ROI x time) on delta DC for the
% language, face and limb ROIs.
%
% Labels: t1 = before, t2 = after first grade
%
% Input:  <base ROI>_overlap_Dice_results.mat from compute_dice_vs_chance.m
% Output: bar graph saved as .png; t-test and ANOVA tables printed to the
%         command window
%
% Requires the Statistics and Machine Learning Toolbox.
% Run once per base ROI — change baseROI in USER SETTINGS below.

%% USER SETTINGS
% OPTIONS: mOTS_words | pOTS_words | mOTS_lingu_t1 | mOTS_lingu_t2 | mOTS_limbs_t1
baseROI = 'pOTS_words';

% Directory containing the results of compute_dice_vs_chance.m
% (the figure is saved here as well)
outDir = 'path/to/your/results/output_DC';

%% Load results
load(fullfile(outDir, [baseROI '_overlap_Dice_results.mat']), ...
    'pairs', 'diceObserved', 'diceChance', 'results');

% Delta DC; rows = subjects, columns = comparison ROIs (same order as pairs)
D        = diceObserved - diceChance;
roiNames = pairs(:, 2);

%% Group stats (ignoring missing ROIs)
n   = sum(~isnan(D), 1);
mu  = mean(D, 1, 'omitnan');
sem = std(D, 0, 1, 'omitnan') ./ sqrt(n);

%% Figure
figure;
bar(mu);
hold on;
errorbar(1:numel(mu), mu, sem, 'k.', 'LineWidth', 1.5);
yline(0, '--');
xticks(1:numel(roiNames));
xticklabels(roiNames);
xtickangle(45);
ylabel('Dice observed - Dice chance');
box off;

saveas(gcf, fullfile(outDir, [baseROI '_DC_chance_against_observed.png']));

%% One-tailed t-tests of delta DC against 0 (from compute_dice_vs_chance.m)
tTestResults = table(roiNames, mu', n', [results.tstat]', [results.p]', ...
    'VariableNames', {'ROI', 'MeanDifference', 'N', 't', 'pOneTailed'});
disp(tTestResults);

%% Repeated-measures ANOVA: ROI (3) x time (2) on delta DC
% Only for the word ROIs, which are compared with language, face and limb
% ROIs at both timepoints. Subjects missing any of the six ROIs are excluded.
switch baseROI
    case 'mOTS_words'
        facesROI = 'lh_mFus_faces';
    case 'pOTS_words'
        facesROI = 'lh_pFus_faces';
    otherwise
        facesROI = '';
end

if ~isempty(facesROI)
    % Columns are selected by ROI name, so they always match the design below
    anovaROIs = {'lh_mOTS_lingu_t1', 'lh_mOTS_lingu_t2', ...
                 [facesROI '_t1'],   facesROI, ...
                 'lh_mOTS_limbs_t1', 'lh_OTS_limbs'};
    [found, cols] = ismember(anovaROIs, pairs(:, 1));
    assert(all(found), 'Not all ROIs needed for the ANOVA were found.');

    table_for_rmANOVA = array2table(D(:, cols), 'VariableNames', ...
        {'Lingu_1','Lingu_2','Faces_1','Faces_2','Limbs_1','Limbs_2'});

    % Within-subject design — same order as the columns above
    WithinDesign = table( ...
        categorical({'lingu'; 'lingu'; 'faces'; 'faces'; 'limbs'; 'limbs'}), ...
        categorical({'t1'; 't2'; 't1'; 't2'; 't1'; 't2'}), ...
        'VariableNames', {'ROI', 'time'});

    % Fit the model and run the ANOVA
    rm = fitrm(table_for_rmANOVA, ...
        'Lingu_1,Lingu_2,Faces_1,Faces_2,Limbs_1,Limbs_2~1', ...
        'WithinDesign', WithinDesign);
    ranovatable = ranova(rm, 'WithinModel', 'ROI*time');
    disp(ranovatable);

    % Post-hoc comparisons between ROIs at each timepoint (Tukey-Kramer)
    multcompare(rm, 'ROI', 'by', 'time', 'ComparisonType', 'tukey-kramer')
end
