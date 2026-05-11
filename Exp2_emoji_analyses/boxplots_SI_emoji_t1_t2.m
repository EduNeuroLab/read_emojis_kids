%%% Boxplots of Selectivity Indices — Experiment 2 (symbolic language / emoji task)
%
% Generates boxplots of per-subject SIs (language vs. color task) for both
% timepoints (before/after first grade) for a chosen ROI.
% Color SI is derived as the negative of the language SI.
%
% Produces two figure versions:
%   version 1: outliers only shown as open circles
%   version 2: all subject dots shown with jitter
%
% Input:  .mat files from calculate_SI_betas_emoji.m
% Output: figures saved as .tiff, .jpeg, .pdf
%
% Run once per ROI — change ROI in USER SETTINGS below.

%% USER SETTINGS
ROI = 'lh_mOTS_words';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing SI .mat files from calculate_SI_betas_emoji.m
baseDir = '/path/to/data/results/selectivity_indices/exp2';

% Directory where figures will be saved
outputDir = '/path/to/data/results/figures/exp2';

%% Load SI data
tmp = load(fullfile(baseDir, ROI + '_SI_lingu_vs_color_emoji_t1.mat'));
SI_emoji_t1_lingu = tmp.lingu_vs_color_emoji_t1;

tmp = load(fullfile(baseDir, ROI + '_SI_lingu_vs_color_emoji_t2.mat'));
SI_emoji_t2_lingu = tmp.lingu_vs_color_emoji_t2;

% Color SI is the mirror image of the language SI
SI_emoji_t1_color = -SI_emoji_t1_lingu;
SI_emoji_t2_color = -SI_emoji_t2_lingu;

%% Assemble data matrix [subjects x 4 conditions]
% Columns: language t1, language t2, color t1, color t2
data = [SI_emoji_t1_lingu, SI_emoji_t2_lingu, SI_emoji_t1_color, SI_emoji_t2_color];

%% Colors and plot settings
% language task = teals (light t1 / dark t2), color task = browns (light t1 / dark t2)
cols = [72 188 188;
         0 150 160;
       220 188 160;
       145 105  63] / 255;

darkFactor = 0.7;
alphaVal   = 0.7;
dotSize    = 35;
jitterAmt  = 0.08;
xpos       = [0.85, 1.15, 1.85, 2.15];  % x positions for paired bars within each task group

if ~exist(outputDir, 'dir'); mkdir(outputDir); end

%% Loop over two figure versions
for version = 1:2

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

        if version == 1
            % Version 1: outliers only as open circles
            if ~isempty(outliers)
                scatter(repmat(xc, numel(outliers), 1), outliers, dotSize, ...
                    'o', 'MarkerEdgeColor', cols(k,:)*darkFactor, ...
                    'MarkerFaceColor', 'none', 'LineWidth', 1.5);
            end
        else
            % Version 2: all subject dots with jitter
            xjitter = xc + (rand(nSub,1) - 0.5) * 2 * jitterAmt;
            scatter(xjitter, y, dotSize, 'filled', ...
                'MarkerFaceColor', cols(k,:)*darkFactor, ...
                'MarkerFaceAlpha', alphaVal, ...
                'MarkerEdgeColor', 'none');
        end
    end

    % Zero line for reference (SI = 0 means no preference)
    plot([0.5, 2.5], [0, 0], 'k--', 'LineWidth', 0.8);

    % Axes styling
    set(gca, 'XTick', [1, 2], 'XTickLabel', {'Linguistic', 'Color'}, ...
        'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold', 'LineWidth', 2);
    xlim([0.5 2.5]);
    ylim([-0.2 0.3]);
    yticks([-0.2, -0.1, 0, 0.1, 0.2, 0.3]);
    ylabel('Selectivity index', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
    pbaspect([1 1.5 1]);
    box off

    % Save figure as tiff, jpeg and pdf
    fileBase = sprintf('%s_SI_emoji_lingu_vs_color', ROI);
    if version == 1
        suffix = '_boxplot_outliers_only';
    else
        suffix = '_boxplot_all_dots';
    end
    print(figHandle, fullfile(outputDir, fileBase + suffix), '-dtiff', '-r600');
    print(figHandle, fullfile(outputDir, fileBase + suffix), '-djpeg', '-r600');
    print(figHandle, fullfile(outputDir, fileBase + suffix), '-dpdf',  '-r600');

end
