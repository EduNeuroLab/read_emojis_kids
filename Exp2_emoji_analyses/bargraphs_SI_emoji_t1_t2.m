%%% Bar graphs of Selectivity Indices — Experiment 2 (symbolic language / emoji task)
%
% Generates bar plots of per-subject SIs (language vs. color task) for both
% timepoints (before/after first grade) for a chosen ROI, with SEM error
% bars and individual subject dots overlaid.
% Color SI is derived as the negative of the language SI.
%
% Labels: L = language task, C = color task; 1 = before, 2 = after first grade
%
% Input:  .mat files from calculate_SI_betas_emoji.m
% Output: figure saved as .tiff, .jpeg, .pdf
%
% Run once per ROI — change ROI in USER SETTINGS below.

%% USER SETTINGS
ROI = 'lh_mOTS_words';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing SI .mat files from calculate_SI_betas_emoji.m
baseDir = '/path/to/data/results/selectivity_indices/exp2';

% Directory where figures will be saved
outputFolder = '/path/to/data/results/figures/exp2';

%% Load SI data for both timepoints
tmp = load(fullfile(baseDir, ROI + '_SI_lingu_vs_color_emoji_t1.mat'));
SI_emoji_t1_lingu = tmp.lingu_vs_color_emoji_t1;

tmp = load(fullfile(baseDir, ROI + '_SI_lingu_vs_color_emoji_t2.mat'));
SI_emoji_t2_lingu = tmp.lingu_vs_color_emoji_t2;

% Color SI is the mirror image of the language SI
SI_emoji_t1_color = -SI_emoji_t1_lingu;
SI_emoji_t2_color = -SI_emoji_t2_lingu;

%% Assemble data matrix and compute group stats
% Columns: language t1, language t2, color t1, color t2
data   = [SI_emoji_t1_lingu, SI_emoji_t2_lingu, SI_emoji_t1_color, SI_emoji_t2_color];
labels = {'L1' 'L2' 'C1' 'C2'};

xvalues = mean(data, 1);
xerror  = std(data, 0, 1) ./ sqrt(size(data,1));

%% Colors
% language task = teals (light t1 / dark t2), color task = browns (light t1 / dark t2)
cols = [72 188 188;
         0 150 160;
       220 188 160;
       145 105  63] / 255;

%% Figure
figHandle = figure('Color','w'); hold on

% Bars — uses mybar (custom lab function) if available, else built-in bar
usedMyBar = false;
if exist('mybar','file') == 2
    cap = char(labels);
    try
        mybar(xvalues, xerror, cap, [], cols, 2);
        usedMyBar = true;
    catch
    end
end

if ~usedMyBar
    b = bar(1:numel(xvalues), xvalues, 'FaceAlpha', 0.6, 'BarWidth', 0.3);
    for k = 1:numel(xvalues)
        b.CData(k,:) = cols(k,:);
    end
end

% Individual subject dots
dotSize    = 35;
darkFactor = 0.7;
alphaVal   = 0.7;

for k = 1:size(data,2)
    x = repmat(k, size(data,1), 1);
    dotColor = cols(k,:) * darkFactor;
    scatter(x, data(:,k), dotSize, 'filled', ...
        'MarkerFaceColor', dotColor, ...
        'MarkerFaceAlpha', alphaVal, ...
        'MarkerEdgeColor', 'none');
end

errorbar(1:numel(xvalues), xvalues, xerror, 'k', 'LineStyle','none', 'LineWidth',1.5);

%% Axes styling
set(gca, 'XTick', 1:numel(labels), 'XTickLabel', labels, ...
    'FontSize',16, 'FontName','Arial', 'FontWeight','bold', 'LineWidth',2);
ylim([-0.2 0.3]);
yticks(-0.2:0.1:0.3);
ylabel('Selectivity index','FontSize',16,'FontName','Arial','FontWeight','bold');
pbaspect([1 1.5 1]);
box off

%% Save figure as tiff, jpeg and pdf
if ~exist(outputFolder, 'dir'); mkdir(outputFolder); end

fileBase = sprintf('%s_SI_emoji_lingu_vs_color', ROI);
print(figHandle, fullfile(outputFolder, fileBase + '_scatter'), '-dtiff', '-r600');
print(figHandle, fullfile(outputFolder, fileBase + '_scatter'), '-djpeg', '-r600');
print(figHandle, fullfile(outputFolder, fileBase + '_scatter'), '-dpdf',  '-r600');
