%%% Correlations of mOTS-symL size with text selectivity — Experiments 1 and 2
%
% Correlates the size of mOTS-symL (defined before or after first grade)
% with the text selectivity of the same region after first grade. Makes one
% figure per mOTS-symL ROI. Only children with an mOTS-symL ROI are included.
%
% Labels: t1 = before, t2 = after first grade (when mOTS-symL was defined)
%         mOTS-symL = language-task ROI (lh_mOTS_lingu)
%         SI = selectivity index, loc2 = experiment 1 (localizer) after
%         first grade
%
% Input:  ROI sizes (lh_mOTS_lingu_t1/t2_roisize.mat)
%         selectivity indices (lh_mOTS_lingu_t1/t2_SI_words_vs_all_loc2.mat)
% Output: figures saved as .pdf, .png
%
% Requires the Statistics and Machine Learning Toolbox.

clear; close all; clc;

%% USER SETTINGS
% Directory containing the ROI size .mat files
dataDir = 'path/to/your/data';

% Directory containing the selectivity index (SI) .mat files
siDir = 'path/to/your/selectivity_indices';

% Directory where figures will be saved
outputDir = 'path/to/your/results/figures/correlations';

if ~isfolder(outputDir)
    mkdir(outputDir);
end

%% Load ROI sizes
roi_t1 = load(fullfile(dataDir, 'lh_mOTS_lingu_t1_roisize.mat'), 'roisize');
roi_t2 = load(fullfile(dataDir, 'lh_mOTS_lingu_t2_roisize.mat'), 'roisize');

roiSize_t1 = roi_t1.roisize(:, 1);
roiSize_t2 = roi_t2.roisize(:, 1);

%% Load SI vectors
siFile_t1 = load(fullfile(siDir, ...
    'lh_mOTS_lingu_t1_SI_words_vs_all_loc2.mat'));
siFile_t2 = load(fullfile(siDir, ...
    'lh_mOTS_lingu_t2_SI_words_vs_all_loc2.mat'));

% SI_words_vs_all_loc2 = variable name saved in the files
si_t1 = siFile_t1.SI_words_vs_all_loc2;
si_t2 = siFile_t2.SI_words_vs_all_loc2;

%% Correlate each ROI size with its matching SI
roiSizes = {roiSize_t1, roiSize_t2};
siValues = {si_t1, si_t2};
roiNames = {'lh_mOTS_lingu_t1', 'lh_mOTS_lingu_t2'};

for k = 1:2
    roiSize = roiSizes{k};
    y = siValues{k};

    % Keep only subjects with an ROI, preserving their original order
    roiSize = roiSize(roiSize > 0 & isfinite(roiSize));

    if numel(roiSize) ~= numel(y)
        error('%s: After removing zero ROI sizes, there are %d ROI values but %d SI values.', ...
            roiNames{k}, numel(roiSize), numel(y));
    end

    % Remove any remaining non-finite pairs
    valid = isfinite(roiSize) & isfinite(y);
    x = roiSize(valid);
    y = y(valid);

    [r, p] = corr(x, y, 'Type', 'Pearson');
    n = numel(x);

    % 95% confidence interval for Pearson r
    z = atanh(r);
    seZ = 1 / sqrt(n - 3);
    zCrit = -norminv(0.025);
    rCI = tanh([z - zCrit * seZ, z + zCrit * seZ]);

    fprintf('%s: r = %.3f, 95%% CI [%.3f, %.3f], p = %.4f, N = %d\n', ...
        roiNames{k}, r, rCI(1), rCI(2), p, n);

    % Regression line + 95% CI band
    mdl = fitlm(x, y);
    xx = linspace(min(x), max(x), 200)';
    [yFit, yCI] = predict(mdl, xx);

    % Figure
    fig = figure('Color', 'w');
    hold on;

    color = [0 150 160] / 255;
    fill([xx; flipud(xx)], [yCI(:,1); flipud(yCI(:,2))], ...
        color, 'FaceAlpha', 0.18, 'EdgeColor', 'none');
    plot(xx, yFit, 'Color', color, 'LineWidth', 2.5);
    scatter(x, y, 70, 'filled', 'MarkerFaceColor', color);

    xlabel('ROI size (number of voxels)');
    ylabel('Words vs. all SI (loc2)');
    title(sprintf('%s: r = %.2f, 95%% CI [%.2f, %.2f], p = %.3g, N = %d', ...
        roiNames{k}, r, rCI(1), rCI(2), p, n), 'Interpreter', 'none');

    box off;
    grid on;

    % Save figure as pdf and png
    fileBase = fullfile(outputDir, [roiNames{k} '_roisize_vs_loc2_SI']);
    exportgraphics(fig, [fileBase '.pdf'], 'ContentType', 'vector');
    exportgraphics(fig, [fileBase '.png'], 'Resolution', 300);
end
