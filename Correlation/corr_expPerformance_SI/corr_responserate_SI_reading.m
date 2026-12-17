%%% Correlations of response rate with selectivity and reading fluency — Experiment 2 (symbolic language / emoji task)
%
% Correlates the response rate in experiment 2 (before and after first
% grade) with reading fluency, text selectivity and symbolic language
% selectivity in mOTS-words (Fig. S15A). Makes one figure per predictor
% with both timepoints overlaid (4 figures, 8 correlations).
%
% Labels: t1 = before, t2 = after first grade
%         loc = experiment 1 (localizer), lingu = symbolic language task
%         SI = selectivity index, reading = SLRT-II word reading (percentile)
%
% Input:  response rates (emoji_t1/t2_resp_rate.mat, from emoji_response_rate.m)
%         selectivity indices (lh_mOTS_words_SI_*.mat)
%         reading scores (readingscore_final.xlsx)
% Output: figures saved as .tiff, .jpg, .pdf; results table saved as .csv
%
% Requires parseReadingColumn.m and the Statistics and Machine Learning Toolbox.

clear; clc; close all;

%% USER SETTINGS
% Directory containing the behavioral .mat files
dataDir = 'path/to/your/data';

% Directory containing the selectivity index (SI) .mat files
siDir = 'path/to/your/selectivity_indices';

% Excel file with the reading scores
readingFile = 'path/to/your/data/readingscore_final.xlsx';

% Directory where figures and result tables will be saved
outputFolder = 'path/to/your/results/figures/correlations';

readingCol   = 3;              % 3 = t2 word reading
excludeLoc   = [4 16];         % children without SI loc data (positions in the subject list)
corrType     = 'Pearson';      % 'Pearson' or 'Spearman' (plots use linear fits, so Pearson matches them)
doPlots      = true;
saveFigs     = true;           % save figures (tiff / jpg / pdf, 600 dpi) + results table at the end
ROI          = 'mOTS_words';   % used in all file names

% Fixed x-axes for the SI plots (limits + ticks). Reading keeps an automatic axis.
xLimLoc     = [0 0.3];     xTicksLoc   = 0:0.1:0.3;
xLimLingu   = [-0.2 0.2];     xTicksLingu = -0.2:0.1:0.2;
xTickFormat = '%.1f';         % tick label format for the SI axes

%% Colors (lighter = t1, darker = t2)
col_lingu1 = [ 72 188 188] / 255;   % Symbolic Language SI before first grade / t1
col_lingu2 = [  0 150 160] / 255;   % Symbolic Language SI after first grade  / t2
col_loc1   = [160 202 120] / 255;   % text (loc) SI, t1
col_loc2   = [ 94 179  66] / 255;   % text (loc) SI, t2
col_read1  = [190 190 190] / 255;   % reading score, t1 (light grey)
col_read2  = [ 90  90  90] / 255;   % reading score, t2 (dark grey)

%% Load data
% Each .mat is loaded into a struct and the first variable is taken, so the
% script does not depend on the variable names stored inside the files.
respT1  = loadFirstVar(dataDir, 'emoji_t1_resp_rate.mat');   % in %
respT2  = loadFirstVar(dataDir, 'emoji_t2_resp_rate.mat');
siLoc   = loadFirstVar(siDir, 'lh_mOTS_words_SI_words_vs_all_loc2.mat');
siLinT1 = loadFirstVar(siDir, 'lh_mOTS_words_SI_lingu_vs_color_emoji_t1.mat');
siLinT2 = loadFirstVar(siDir, 'lh_mOTS_words_SI_lingu_vs_color_emoji_t2.mat');

%% Reading scores
T = readtable(readingFile, ...
    'ReadVariableNames', false, 'TextType', 'string');
reading = parseReadingColumn(T{:, readingCol});
reading = reading(:);

%% Size check
nAll = numel(respT1);
fprintf('N children (response rate t1): %d\n', nAll);
fprintf('respT2 %d | reading %d | SI lingu t1 %d | SI lingu t2 %d | SI loc %d\n', ...
    numel(respT2), numel(reading), numel(siLinT1), numel(siLinT2), numel(siLoc));

idxAll = (1:nAll)';
idxLoc = setdiff(idxAll, excludeLoc);        % children with SI loc data
assert(numel(siLoc) == numel(idxLoc), ...
    'SI loc has %d values but %d children remain after excluding %s.', ...
    numel(siLoc), numel(idxLoc), mat2str(excludeLoc));

%% Define outcomes & predictors
col = @(v) v(:);
outcomes = struct( ...
    'name', {'Response rate t1','Response rate t2'}, ...
    'data', {col(respT1), col(respT2)});

% 'useLocIdx' = true -> predictor only exists for children in idxLoc,
% so the outcome is subset to those children for this correlation.
% 'xLim' / 'xTicks' -> fixed x-axis; empty = automatic (data range + 5%).
predictors = struct( ...
    'name',      {'Reading performance (t2)','SI loc words','SI lingu t1','SI lingu t2'}, ...
    'tag',       {'reading_fluency','SI_loc_text','SI_lingu_t1_before_1st_grade','SI_lingu_t2_after_1st_grade'}, ...
    'xlabel',    {'Reading fluency [%tile]', ...
                  'Text SI after 1st grade [AU]', ...
                  'Symbolic Language SI before 1st grade [AU]', ...
                  'Symbolic Language SI after 1st grade [AU]'}, ...
    'colors',    {[col_read1; col_read2], [col_loc1; col_loc2], ...
                  [col_lingu1; col_lingu2], [col_lingu1; col_lingu2]}, ...
    'data',      {col(reading), col(siLoc), col(siLinT1), col(siLinT2)}, ...
    'useLocIdx', {false, true, false, false}, ...
    'xLim',      {[], xLimLoc,   xLimLingu,   xLimLingu}, ...
    'xTicks',    {[], xTicksLoc, xTicksLingu, xTicksLingu});

%% Run correlations
nO = numel(outcomes);
nP = numel(predictors);
rows = cell(nO*nP, 6);
k = 0;

for o = 1:nO
    for p = 1:nP
        y = outcomes(o).data;
        x = predictors(p).data;

        if predictors(p).useLocIdx
            y = y(idxLoc);               % drop children without SI loc data
        end
        assert(numel(x) == numel(y), ...
            'Length mismatch: %s (%d) vs %s (%d)', ...
            predictors(p).name, numel(x), outcomes(o).name, numel(y));

        [r, pval] = corr(x, y, 'Type', corrType, 'Rows', 'complete');
        nUsed = sum(~isnan(x) & ~isnan(y));

        k = k + 1;
        rows(k,:) = {outcomes(o).name, predictors(p).name, nUsed, r, pval, ''};
    end
end

%% Results table
res = cell2table(rows, 'VariableNames', ...
    {'Outcome','Predictor','N','r','p_uncorr','Note'});

% Correction for multiple comparisons (8 tests): Bonferroni and Benjamini-Hochberg FDR
m = height(res);
res.p_bonf = min(res.p_uncorr * m, 1);
[ps, order] = sort(res.p_uncorr);
q = ps .* m ./ (1:m)';
q = flipud(cummin(flipud(q)));            % enforce monotonicity
res.q_FDR = nan(m,1);
res.q_FDR(order) = min(q, 1);
res.Note = [];

disp(res);

%% Plots (4 figures)
% One figure per predictor, response rate t1 and t2 overlaid:
% CI band + regression line + open markers (circle = t1, triangle = t2).
if doPlots
    mk      = {'o', '^'};
    outTag  = 'resp_rate_t1_t2';                    % both time points are overlaid in each figure
    yLabel  = 'Response rate [%]';
    yLims   = [0 100];                              % response rate capped at 100 %

    % Warn if any data point falls outside a fixed x-axis (it would not be visible)
    for p = 1:numel(predictors)
        lim = predictors(p).xLim;
        if isempty(lim), continue; end
        d    = predictors(p).data;
        nOut = sum(d < lim(1) | d > lim(2));
        if nOut > 0
            warning('%s: %d value(s) outside the x-axis [%g %g] (data range %.3f to %.3f) - not shown.', ...
                predictors(p).name, nOut, lim(1), lim(2), min(d), max(d));
        end
    end

    figHandles = gobjects(1, nP);   % collected for the save block at the end
    figNames   = cell(1, nP);
    fprintf('\n===== Standardized betas (outcome ~ predictor) =====\n');

    for p = 1:nP
        cols = predictors(p).colors;              % row 1 = t1 (light), row 2 = t2 (dark)
        xs = cell(1,2); ys = cell(1,2); mdl = cell(1,2);

        for s = 1:2
            x = predictors(p).data;
            y = outcomes(s).data;
            if predictors(p).useLocIdx, y = y(idxLoc); end

            ok = ~isnan(x) & ~isnan(y);
            x = x(ok); y = y(ok);
            xs{s} = x; ys{s} = y;

            [r, pval] = corr(x, y, 'Type', corrType);
            mdl{s}    = fitlm(x, y);

            % standardized beta + CI
            xz = (x - mean(x)) / std(x);
            yz = (y - mean(y)) / std(y);
            mz = fitlm(xz, yz);
            ci = coefCI(mz);
            fprintf('%-18s vs %-24s: r = %6.3f, p = %.4f, N = %d | beta = %6.3f [%6.3f, %6.3f]\n', ...
                outcomes(s).name, predictors(p).name, r, pval, numel(x), ...
                mz.Coefficients.Estimate(2), ci(2,1), ci(2,2));
        end

        % x-range for regression line / CI band: full width of the x-axis
        if ~isempty(predictors(p).xLim)
            xLo = predictors(p).xLim(1);          % fixed SI axis, edge to edge
            xHi = predictors(p).xLim(2);
        else
            allx = [xs{1}; xs{2}];
            pad  = 0.05 * (max(allx) - min(allx));
            xLo  = min(allx) - pad;
            xHi  = max(allx) + pad;
        end
        xx = linspace(xLo, xHi, 200)';

        figHandles(p) = figure('Color', 'w'); hold on
        figNames{p}   = sprintf('corr_%s_%s_vs_%s', ROI, outTag, predictors(p).tag);
        % CI bands
        for s = 1:2
            [~, yci] = predict(mdl{s}, xx, 'Alpha', 0.05);
            fill([xx; flipud(xx)], [yci(:,1); flipud(yci(:,2))], cols(s,:), ...
                'FaceAlpha', 0.15, 'EdgeColor', 'none', 'HandleVisibility', 'off');
        end
        % Regression lines
        for s = 1:2
            ypred = predict(mdl{s}, xx);
            plot(xx, ypred, 'Color', cols(s,:), 'LineWidth', 2.5, 'HandleVisibility', 'off');
        end
        % Markers (on top)
        for s = 1:2
            plot(xs{s}, ys{s}, mk{s}, 'MarkerSize', 7, ...
                'MarkerEdgeColor', cols(s,:), 'MarkerFaceColor', 'none', ...
                'LineWidth', 1.2, 'LineStyle', 'none');
        end

        % Formatting
        xlabel(predictors(p).xlabel, 'FontSize', 16, 'FontWeight', 'bold')
        ylabel(yLabel,               'FontSize', 16, 'FontWeight', 'bold')
        if ~isempty(predictors(p).xLim)
            xlim(predictors(p).xLim)
            xticks(predictors(p).xTicks)
            xticklabels(compose(xTickFormat, predictors(p).xTicks))
        else
            xlim([xx(1) xx(end)])
        end
        ylim(yLims)
        set(gca, 'FontSize', 14, 'LineWidth', 1.5, 'TickDir', 'out')
        box off
        pbaspect([1.2 1 1])
    end
end

%% Save figures & results
% File names: corr_<ROI>_resp_rate_t1_t2_vs_<predictor>_scatter.<ext>
%   predictor : reading_fluency | SI_loc_text | SI_lingu_t1_before_1st_grade | SI_lingu_t2_after_1st_grade
%   e.g. corr_mOTS_words_resp_rate_t1_t2_vs_SI_loc_text_scatter.pdf
if saveFigs
    if ~exist(outputFolder, 'dir'), mkdir(outputFolder); end

    % --- figures ---
    if doPlots
        fprintf('\n===== Saving figures to %s =====\n', outputFolder);
        for p = 1:nP
            fileBase = [figNames{p} '_scatter'];
            fh = figHandles(p);
            print(fh, fullfile(outputFolder, [fileBase '.tiff']), '-dtiff', '-r600');
            print(fh, fullfile(outputFolder, [fileBase '.jpg']),  '-djpeg', '-r600');
            print(fh, fullfile(outputFolder, [fileBase '.pdf']),  '-dpdf',  '-r600');
            fprintf('  %s\n', fileBase);
        end
    end

    % --- results table (one row per correlation, with the matching figure name) ---
    nRes  = height(res);
    p_idx = mod((1:nRes)' - 1, nP) + 1;    % predictor index (1-4)
    res.Figure = strings(nRes, 1);
    for i = 1:nRes
        res.Figure(i) = string(sprintf('corr_%s_resp_rate_t1_t2_vs_%s', ROI, predictors(p_idx(i)).tag));
    end
    resFile = fullfile(outputFolder, sprintf('corr_%s_resp_rate_results_%s.csv', ROI, lower(corrType)));
    writetable(res, resFile);
    fprintf('Results table saved: %s\n', resFile);
end

%% Local functions
function v = loadFirstVar(dataDir, fname)
    S  = load(fullfile(dataDir, fname));
    fn = fieldnames(S);
    if numel(fn) > 1
        warning('%s contains %d variables; using "%s".', fname, numel(fn), fn{1});
    end
    v = S.(fn{1});
end