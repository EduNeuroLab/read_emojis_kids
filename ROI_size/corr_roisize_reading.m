%%% Correlations of ROI size with reading fluency — mOTS-symL and main ROIs
%
% Correlates the size of mOTS-words, pOTS-words, OTS-limbs and mOTS-symL
% with reading fluency after first grade (Fig. S16). Makes one figure per
% ROI and one combined figure for mOTS-symL before and after first grade.
%
% Labels: t1 = before, t2 = after first grade
%         mOTS-symL = language-task ROI (mOTS_lingu)
%         reading = SLRT-II word reading (percentile)
%
% Input:  ROI sizes in mm³ (<hemi>_<ROI>_roisize.mat)
%         reading scores (readingscore_final.xlsx)
% Output: figures saved as .pdf, .jpg, .tif; results table saved as .csv
%
% Children without a given ROI are included with an ROI size of 0 mm³.
% Requires parseReadingColumn.m and the Statistics and Machine Learning Toolbox.

clear; close all; clc;

%% USER SETTINGS
% Directory containing the ROI size .mat files
dataDir = 'path/to/your/data';

% Excel file with the reading scores
readingFile = 'path/to/your/data/readingscore_final.xlsx';

% Directory where figures and result tables will be saved
outputDir = 'path/to/your/results/figures/correlations';

hemi        = 'lh';   % prefix of the saved ROI-size files, e.g. lh_mOTS_words_roisize.mat
readingCol  = 3;      % 3 = t2 word reading
alpha       = 0.05;
nBoot       = 5000;
nTicksX     = 5;      % approx. number of x-axis intervals (auto-scaled per ROI)

if ~isfolder(outputDir)
    mkdir(outputDir);
end

%% ROI definitions: name + color
% Optional per ROI: xMax = fixed x-limit, xStep = fixed tick spacing.
% Leave [] for automatic scaling.
rois = struct( ...
    'name',  {'mOTS_lingu_t1',   'mOTS_lingu_t2',  'mOTS_words',     'pOTS_words',    'OTS_limbs'}, ...
    'color', {[72 188 188]/255,  [0 150 160]/255,  [78 171 69]/255,  [12 98 19]/255,  [248 148 18]/255}, ...
    'xMax',  {160,               160,              [],               1400,            1400}, ...
    'xStep', {40,                40,               [],               200,             200});

% Combined panel: mOTS-symL before vs. after first grade
mergeIdx    = [1 2];  % mOTS_lingu_t1 + mOTS_lingu_t2
mergeXMax   = 160;
mergeXStep  = 40;

%% Load reading scores (same for all ROIs)
T = readtable(readingFile, ...
    'ReadVariableNames', false, 'TextType', 'string');
yAll = parseReadingColumn(T{:, readingCol});
yAll = yAll(:);

%% Loop over ROIs
nRoi  = numel(rois);
stats = table('Size', [nRoi 11], ...
    'VariableTypes', [{'string'}, repmat({'double'}, 1, 10)], ...
    'VariableNames', {'ROI', 'N', 'nWithROI', 'r', 'r_CIlow', 'r_CIhigh', 'p', ...
                      'rho', 'rho_CIlow', 'rho_CIhigh', 'p_rho'});
roiData = struct('x', cell(1, nRoi), 'y', cell(1, nRoi));

for iRoi = 1:nRoi
    roiName = sprintf('%s_%s', hemi, rois(iRoi).name);
    color   = rois(iRoi).color;
    fprintf('\n===== %s =====\n', roiName);

    % Load ROI sizes
    S = load(fullfile(dataDir, [roiName '_roisize.mat']));
    roiSize = S.roisize(:, 1);

    if numel(roiSize) ~= numel(yAll)
        error('%s: %d ROI sizes but %d reading scores.', roiName, numel(roiSize), numel(yAll));
    end

    % Keep only subjects with valid values in both
    valid  = isfinite(roiSize) & isfinite(yAll);
    xValid = roiSize(valid);
    yValid = yAll(valid);
    n      = numel(xValid);

    % Pearson
    [r, p] = corr(xValid, yValid, 'Type', 'Pearson');
    z     = atanh(r);
    seZ   = 1 / sqrt(n - 3);
    zCrit = -norminv(alpha / 2);
    rCI   = tanh([z - zCrit * seZ, z + zCrit * seZ]);
    fprintf('Pearson r = %.3f, 95%% CI [%.3f, %.3f], p = %.4f, N = %d\n', ...
        r, rCI(1), rCI(2), p, n);

    % Spearman
    [rho, pS] = corr(xValid, yValid, 'Type', 'Spearman');
    rhoFun = @(a, b) corr(a, b, 'Type', 'Spearman');
    rhoCI  = bootci(nBoot, {rhoFun, xValid, yValid}, 'Alpha', alpha);
    fprintf('Spearman rho = %.3f, 95%% bootstrap CI [%.3f, %.3f], p = %.4f, N = %d\n', ...
        rho, rhoCI(1), rhoCI(2), pS, n);

    hasROI = xValid > 0;
    stats(iRoi, :) = {string(roiName), n, sum(hasROI), r, rCI(1), rCI(2), p, ...
                      rho, rhoCI(1), rhoCI(2), pS};

    % Keep data for the combined panel
    roiData(iRoi).x   = xValid;
    roiData(iRoi).y   = yValid;
    roiData(iRoi).idx = find(valid);   % subject indices, to match children across ROIs

    % X-axis limits/ticks for this ROI (manual if set, otherwise automatic)
    [xLimits, xTickVals] = niceAxis(max(xValid), nTicksX, rois(iRoi).xMax, rois(iRoi).xStep);
    if any(xValid > xLimits(2))
        warning('%s: %d subject(s) exceed the x-limit of %g mm³ and are not shown.', ...
            roiName, sum(xValid > xLimits(2)), xLimits(2));
    end

    % Regression (shaded band = 95% CI of the fitted OLS line, pointwise)
    mdl = fitlm(xValid, yValid);
    xx  = linspace(0, xLimits(2), 200)';
    [yFit, yCI] = predict(mdl, xx, 'Alpha', alpha);

    % Plot
    fig = figure('Color', 'w');
    hold on;

    fill([xx; flipud(xx)], [yCI(:, 1); flipud(yCI(:, 2))], color, ...
        'FaceAlpha', 0.18, 'EdgeColor', 'none');
    plot(xx, yFit, 'Color', color, 'LineWidth', 2.5);

    % All subjects (incl. size 0 = no ROI) in ROI color
    scatter(xValid, yValid, 70, 'filled', ...
        'MarkerFaceColor', color, 'MarkerFaceAlpha', 0.85, ...
        'MarkerEdgeColor', 'w', 'LineWidth', 0.75);

    xlabel('ROI size [mm³]', 'FontSize', 14);
    ylabel('Reading fluency [%tile]', 'FontSize', 14);

    xlim(xLimits);
    xticks(xTickVals);
    ylim([0 100]);          % percentiles: fixed range for all ROIs
    yticks(0:20:100);

    ax = gca;
    set(ax, 'FontSize', 12, 'LineWidth', 1.2, 'TickDir', 'out', 'FontName', 'Arial');
    ax.XTickLabelRotation = 0;   % keep labels horizontal
    ax.XAxis.Exponent     = 0;   % no "x10^3" multiplier, show full numbers
    box off;
    grid off;
    pbaspect([1 1 1]);

    % Save
    fileBase = fullfile(outputDir, sprintf('%s_roiSize_WordReading', roiName));
    exportgraphics(fig, [fileBase '.pdf'], 'ContentType', 'vector');
    exportgraphics(fig, [fileBase '.jpg'], 'Resolution', 600);
    exportgraphics(fig, [fileBase '.tif'], 'Resolution', 600);
    fprintf('Saved: %s.[pdf|jpg|tif]\n', fileBase);

    close(fig);
end

%% Save stats summary for all ROIs
statsFile = fullfile(outputDir, sprintf('%s_roiSize_WordReading_stats.csv', hemi));
writetable(stats, statsFile);
fprintf('\nStats summary saved to:\n%s\n', statsFile);
disp(stats);

%% Combined panel: mOTS-symL t1 + t2
fprintf('\n===== Combined panel: %s =====\n', strjoin({rois(mergeIdx).name}, ' + '));

xMaxAll = max(cellfun(@max, {roiData(mergeIdx).x}));
[xLimits, xTickVals] = niceAxis(xMaxAll, nTicksX, mergeXMax, mergeXStep);
for i = mergeIdx
    nOut = sum(roiData(i).x > xLimits(2));
    if nOut > 0
        warning('%s: %d subject(s) exceed the x-limit of %g mm³ and are not shown.', ...
            rois(i).name, nOut, xLimits(2));
    end
end
xx = linspace(0, xLimits(2), 200)';

fig = figure('Color', 'w');
hold on;

% Pass 1: CI bands + regression lines
for k = 1:numel(mergeIdx)
    i = mergeIdx(k);
    c = rois(i).color;
    mdl = fitlm(roiData(i).x, roiData(i).y);
    [yFit, yCI] = predict(mdl, xx, 'Alpha', alpha);
    fill([xx; flipud(xx)], [yCI(:, 1); flipud(yCI(:, 2))], c, ...
        'FaceAlpha', 0.15, 'EdgeColor', 'none');
    plot(xx, yFit, 'Color', c, 'LineWidth', 2.5);
end

% Pass 2: all children per time point in that time point's color
% (incl. size 0 = no ROI). A child without ROI at both time points gets
% two overlapping dots at x = 0 (one per color).
for k = 1:numel(mergeIdx)
    i = mergeIdx(k);
    c = rois(i).color;
    fprintf('%s: %d child(ren) without ROI (plotted at x = 0)\n', ...
        rois(i).name, sum(roiData(i).x == 0));
    scatter(roiData(i).x, roiData(i).y, 70, 'filled', ...
        'MarkerFaceColor', c, 'MarkerFaceAlpha', 0.85, ...
        'MarkerEdgeColor', 'w', 'LineWidth', 0.75);
end

xlabel('ROI size [mm³]', 'FontSize', 14);
ylabel('Reading fluency [%tile]', 'FontSize', 14);
xlim(xLimits);
xticks(xTickVals);
ylim([0 100]);
yticks(0:20:100);

ax = gca;
set(ax, 'FontSize', 12, 'LineWidth', 1.2, 'TickDir', 'out', 'FontName', 'Arial');
ax.XTickLabelRotation = 0;
ax.XAxis.Exponent     = 0;
box off;
grid off;
pbaspect([1 1 1]);

fileBase = fullfile(outputDir, sprintf('%s_%s_roiSize_WordReading', hemi, ...
    strjoin(strrep({rois(mergeIdx).name}, '_', ''), '_')));
exportgraphics(fig, [fileBase '.pdf'], 'ContentType', 'vector');
exportgraphics(fig, [fileBase '.jpg'], 'Resolution', 600);
exportgraphics(fig, [fileBase '.tif'], 'Resolution', 600);
fprintf('Saved: %s.[pdf|jpg|tif]\n', fileBase);
close(fig);

%% Helper function — niceAxis
function [lims, ticks] = niceAxis(dataMax, nTicks, manualMax, manualStep)
% Returns axis limits [0 upper] and evenly spaced "round" ticks (steps of
% 1, 2 or 5 x 10^k), so labels stay few, readable and horizontal.
% manualMax / manualStep override the automatic limit / tick spacing.
    if nargin < 3, manualMax  = []; end
    if nargin < 4, manualStep = []; end
    if ~isempty(manualMax)
        upper = manualMax;
    else
        upper = max(dataMax, eps) * 1.05;   % 5% headroom so points don't sit on the edge
    end

    if ~isempty(manualStep)
        step = manualStep;
    else
        raw  = upper / nTicks;
        mag  = 10 ^ floor(log10(raw));
        frac = raw / mag;
        if frac <= 1
            step = 1 * mag;
        elseif frac <= 2
            step = 2 * mag;
        elseif frac <= 5
            step = 5 * mag;
        else
            step = 10 * mag;
        end
    end

    if isempty(manualMax)
        upper = ceil(upper / step) * step;
    end
    lims  = [0 upper];
    ticks = 0:step:upper;
end
