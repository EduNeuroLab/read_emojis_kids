%%% Boxplots of Selectivity Indices — Experiment 2 (symbolic language / emoji task)
%
% Generates boxplots of linguistic SI (language > color task) for both
% timepoints (before/after first grade) for a chosen ROI.
% Outliers shown as open circles; no individual subject dots.
%
% Input:  .mat files from calculate_SI_betas_emoji.m
% Output: figure saved as .tiff, .jpeg, .pdf
%
% Run once per ROI — change ROI in USER SETTINGS below.

%% USER SETTINGS
ROI = 'lh_mOTS_words';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing SI .mat files from calculate_SI_betas_emoji.m
baseDir = 'your/base/directory/data';

% Directory where figures will be saved
 outputDir = '/path/to/data/results/figures/exp2';

%% Load SI data
tmp = load(fullfile(baseDir, [ROI '_SI_lingu_vs_color_emoji_t1.mat']));
SI_emoji_t1_lingu = tmp.lingu_vs_color_emoji_t1;

tmp = load(fullfile(baseDir, [ROI '_SI_lingu_vs_color_emoji_t2.mat']));
SI_emoji_t2_lingu = tmp.lingu_vs_color_emoji_t2;

%% Assemble data matrix [subjects x 2 conditions]
% Columns: language t1, language t2 only (color bars removed)
data = [SI_emoji_t1_lingu, SI_emoji_t2_lingu];

%% Colors and plot settings
% language task = blues (light t1 / dark t2)
cols = [135 187 240;
         60 135 215] / 255;

darkFactor = 0.7;
dotSize    = 35;
xpos       = [0.85, 1.15];  % x positions for t1 and t2

%% Figure — outliers shown as open circles, no subject dots
figHandle = figure('Color','w'); hold on

nCond = size(data, 2);
nSub  = size(data, 1);

for k = 1:nCond
    y       = data(:,k);
    q1      = quantile(y, 0.25);
    med     = median(y);
    q3      = quantile(y, 0.75);
    iqr_val = q3 - q1;

    % Whisker endpoints (1.5 x IQR rule)
    lo_pts = y(y >= q1 - 1.5*iqr_val);
    hi_pts = y(y <= q3 + 1.5*iqr_val);
    if isempty(lo_pts); wlo = q1; else; wlo = min(lo_pts); end
    if isempty(hi_pts); whi = q3; else; whi = max(hi_pts); end
    outliers = y(y < wlo | y > whi);

    bw = 0.13;  % half-width of box
    xc = xpos(k);

    % Box
    rectangle('Position', [xc-bw, q1, 2*bw, q3-q1], ...
        'FaceColor', [cols(k,:), 0.4], ...
        'EdgeColor', cols(k,:), ...
        'LineWidth', 1.5);

    % Median line
    plot([xc-bw, xc+bw], [med, med], ...
        'Color', cols(k,:)*darkFactor, 'LineWidth', 2.5);

    % Whiskers
    plot([xc, xc], [q1, wlo], 'Color', cols(k,:), 'LineWidth', 1.5);
    plot([xc, xc], [q3, whi], 'Color', cols(k,:), 'LineWidth', 1.5);

    % Whisker caps
    plot([xc-bw/2, xc+bw/2], [wlo, wlo], 'Color', cols(k,:), 'LineWidth', 1.5);
    plot([xc-bw/2, xc+bw/2], [whi, whi], 'Color', cols(k,:), 'LineWidth', 1.5);

    % Outliers as open circles
    if ~isempty(outliers)
        scatter(repmat(xc, numel(outliers), 1), outliers, dotSize, ...
            'o', 'MarkerEdgeColor', cols(k,:)*darkFactor, ...
            'MarkerFaceColor', 'none', 'LineWidth', 1.5);
    end
end

% Zero line for reference (SI = 0 means no preference)
plot([0.5, 1.5], [0, 0], 'k--', 'LineWidth', 0.8);

% Axes styling
set(gca, 'XTick', [1], 'XTickLabel', {'Linguistic'}, ...
    'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold', 'LineWidth', 2);
xlim([0.5 1.5]);
ylim([-0.2 0.3]);
yticks([-0.2, -0.1, 0, 0.1, 0.2, 0.3]);
ylabel('Selectivity index', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
pbaspect([1 2 1]);
box off

% Save figure as tiff, jpeg and pdf
fileBase = sprintf('%s_SI_emoji_lingu_only_boxplot', ROI);
print(figHandle, fullfile(outputDir, fileBase), '-dtiff', '-r600');
print(figHandle, fullfile(outputDir, fileBase), '-djpeg', '-r600');
print(figHandle, fullfile(outputDir, fileBase), '-dpdf',  '-r600');