%%% Correlations of mOTS-symL size with symbolic language selectivity — Experiment 2 (symbolic language / emoji task)
%
% Correlates the size of mOTS-symL with the symbolic language selectivity
% (language vs color task) of mOTS-words, pOTS-words and OTS-limbs,
% separately before and after first grade (Fig. S13). Makes one figure per
% target ROI with both timepoints overlaid.
%
% Labels: t1 = before, t2 = after first grade
%         mOTS-symL = language-task ROI (lh_mOTS_lingu)
%         SI = selectivity index, lingu = symbolic language task
%
% Input:  ROI sizes in mm³ (lh_mOTS_lingu_t1/t2_roisize.mat)
%         selectivity indices (<ROI>_SI_lingu_vs_color_emoji_t1/t2.mat)
% Output: figures saved as .pdf, .jpg, .tif; results table saved as .csv
%
% Children without mOTS-symL are included with an ROI size of 0 mm³.
% Requires the Statistics and Machine Learning Toolbox.

clear; close all; clc;

%% USER SETTINGS
% Directory containing the ROI size .mat files
roiDir = 'path/to/your/data';

% Directory containing the selectivity index (SI) .mat files
siDir = 'path/to/your/selectivity_indices';

% Directory where figures and result tables will be saved
outputDir = 'path/to/your/results/figures/correlations';

label        = {'t1', 't2'};
alpha        = 0.05;
includeZeros = true;    % true: subjects without mOTS-symL (size 0) enter the correlation
                        % false: only subjects with an mOTS-symL ROI are correlated
lighten      = @(c) c + (1 - c) * 0.45;   % mix 45% white into a color

if ~isfolder(outputDir), mkdir(outputDir); end

%% Predictor: mOTS-symL (lh_mOTS_lingu) size at t1 and t2
sizeROI  = 'lh_mOTS_lingu';
xMax     = 160;
xStep    = 40;
roiSize  = cell(1, 2);
for i = 1:2
    tmp        = load(fullfile(roiDir, sprintf('%s_%s_roisize.mat', sizeROI, label{i})));
    roiSize{i} = tmp.roisize(:, 1);
end

%% Target ROIs whose symbolic language SI is correlated with mOTS-symL size
% missingSubj: subjects without this target ROI (positions in the subject
%              list) -> SI set to NaN. Position 11 = sub-13.
targets = struct( ...
    'name',        {'lh_mOTS_words',  'lh_pOTS_words', 'lh_OTS_limbs'}, ...
    'pretty',      {'mOTS-words',     'pOTS-words',    'OTS-limbs'}, ...
    'color',       {[78 171 69]/255,  [12 98 19]/255,  [248 148 18]/255}, ...
    'missingSubj', {[],               [],              11});

%% Collect stats for a summary table
statRows = {};

%% Loop over target ROIs
for iT = 1:numel(targets)
    T      = targets(iT);
    colors = {lighten(T.color), T.color};   % t1 lighter, t2 ROI color

    % Load SI (lingu vs color, emoji) of the target ROI for t1 and t2
    SI = cell(1, 2);
    for i = 1:2
        f   = fullfile(siDir, sprintf('%s_SI_lingu_vs_color_emoji_%s.mat', T.name, label{i}));
        tmp = load(f);
        fn  = fieldnames(tmp);
        SI{i} = tmp.(fn{1})(:);   % first variable in the file

        % Exclude the SI of subjects without this target ROI
        nSubj = numel(roiSize{i});
        for s = sort(T.missingSubj(:))'
            if numel(SI{i}) == nSubj
                SI{i}(s) = NaN;                                    % row exists -> blank it
            elseif numel(SI{i}) < nSubj
                SI{i} = [SI{i}(1:s-1); NaN; SI{i}(s:end)];         % row skipped -> re-insert as NaN
            end
        end
        if ~isempty(T.missingSubj)
            fprintf('%s %s: excluded subject(s) %s (no ROI).\n', ...
                T.pretty, label{i}, mat2str(T.missingSubj));
        end
    end

    %% Figure
    fig = figure('Color', 'w');
    hold on;
    xx = linspace(0, xMax, 200)';

    for i = 1:2
        if numel(roiSize{i}) ~= numel(SI{i})
            error('%s %s: N mismatch (size N = %d, SI N = %d). Check subject order.', ...
                T.name, label{i}, numel(roiSize{i}), numel(SI{i}));
        end

        valid = isfinite(roiSize{i}) & isfinite(SI{i});
        if ~includeZeros, valid = valid & roiSize{i} > 0; end
        x = roiSize{i}(valid);
        y = SI{i}(valid);

        if any(x > xMax)
            warning('mOTS-symL %s: %d subject(s) exceed x-limit of %g mm³ and are not shown.', ...
                label{i}, sum(x > xMax), xMax);
        end

        [r, p]    = corr(x, y, 'Type', 'Pearson');
        [rho, pS] = corr(x, y, 'Type', 'Spearman');
        fprintf('mOTS-symL size %s vs %s SI %s: Pearson r = %.3f, p = %.4f | Spearman rho = %.3f, p = %.4f | N = %d\n', ...
            label{i}, T.pretty, label{i}, r, p, rho, pS, numel(x));
        statRows(end+1, :) = {T.pretty, label{i}, numel(x), r, p, rho, pS}; %#ok<SAGROW>

        % Regression line + 95% CI band
        mdl = fitlm(x, y);
        [yFit, yCI] = predict(mdl, xx, 'Alpha', alpha);
        fill([xx; flipud(xx)], [yCI(:, 1); flipud(yCI(:, 2))], colors{i}, ...
            'FaceAlpha', 0.18, 'EdgeColor', 'none');
        plot(xx, yFit, 'Color', colors{i}, 'LineWidth', 2.5);

        % Points: all subjects (incl. size 0 = no mOTS-symL) in target ROI color
        scatter(x, y, 70, 'filled', ...
            'MarkerFaceColor', colors{i}, 'MarkerFaceAlpha', 0.85, ...
            'MarkerEdgeColor', 'w', 'LineWidth', 0.75);
    end

    xlabel('mOTS-symL size [mm³]', 'FontSize', 14);
    ylabel(sprintf('Symbolic Language SI in %s [AU]', T.pretty), 'FontSize', 14);

    xlim([0 xMax]);
    xticks(0:xStep:xMax);
    ax = gca;
    set(ax, 'FontSize', 12, 'LineWidth', 1.2, 'TickDir', 'out', 'FontName', 'Arial');
    ax.XTickLabelRotation = 0;
    ax.XAxis.Exponent     = 0;
    box off;
    grid off;
    pbaspect([1 1 1]);

    %% Save figure as pdf, jpg and tif
    fileBase = fullfile(outputDir, sprintf('mOTS_symL_size_corr_%s_SI_lingu_t1t2', T.name));
    exportgraphics(fig, [fileBase '.pdf'], 'ContentType', 'vector');
    exportgraphics(fig, [fileBase '.jpg'], 'Resolution', 600);
    exportgraphics(fig, [fileBase '.tif'], 'Resolution', 600);
    fprintf('Saved: %s.[pdf|jpg|tif]\n', fileBase);

    close(fig);
end

%% Save summary table
statsTbl = cell2table(statRows, 'VariableNames', ...
    {'TargetROI', 'Timepoint', 'N', 'Pearson_r', 'Pearson_p', 'Spearman_rho', 'Spearman_p'});
disp(statsTbl);
writetable(statsTbl, fullfile(outputDir, 'mOTS_symL_size_corr_SI_lingu_stats.csv'));
