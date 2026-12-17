%%% Correlations of reaction time with selectivity and reading fluency — Experiment 2 (symbolic language / emoji task)
%
% Correlates the reaction time in experiment 2 (before and after first
% grade) with reading fluency, text selectivity and symbolic language
% selectivity in mOTS-words (Fig. S15B). Makes one figure per predictor
% with both timepoints overlaid (4 figures, 8 correlations). Reaction times
% separated by task are also correlated (16 correlations, no figures).
%
% Labels: t1 = before, t2 = after first grade
%         loc = experiment 1 (localizer), lingu = symbolic language task
%         SI = selectivity index, reading = SLRT-II word reading (percentile)
%
% Input:  reaction times in seconds (emoji_t1/t2_rt.mat and, separated by
%         task, emoji_t1/t2_color_rt.mat and emoji_t1/t2_lingu_rt.mat)
%         selectivity indices (lh_mOTS_words_SI_*.mat)
%         reading scores (readingscore_final.xlsx)
% Output: figures saved as .tiff, .jpg, .pdf; results tables saved as .csv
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
saveFigs     = true;           % save figures (tiff / jpg / pdf, 600 dpi) + results tables at the end
ROI          = 'mOTS_words';   % used in all file names

% Fixed x-axes for the SI plots (limits + ticks). Reading keeps an automatic axis.
xLimLoc     = [0 0.3];        xTicksLoc   = 0:0.1:0.3;
xLimLingu   = [-0.2 0.2];     xTicksLingu = -0.2:0.1:0.2;
xTickFormat = '%.1f';         % tick label format for the SI axes

% RT files (in dataDir), stored in seconds
rtFileT1 = 'emoji_t1_rt.mat';
rtFileT2 = 'emoji_t2_rt.mat';

% RT separated by task (stats only, no figures)
doTaskSplit  = true;
taskRtFiles  = {'emoji_t1_color_rt.mat', 'emoji_t1_lingu_rt.mat', ...
                'emoji_t2_color_rt.mat', 'emoji_t2_lingu_rt.mat'};
taskRtNames  = {'RT t1 color', 'RT t1 lingu', ...
                'RT t2 color', 'RT t2 lingu'};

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
rtT1    = loadFirstVar(dataDir, rtFileT1);
rtT2    = loadFirstVar(dataDir, rtFileT2);
siLoc   = loadFirstVar(siDir, 'lh_mOTS_words_SI_words_vs_all_loc2.mat');
siLinT1 = loadFirstVar(siDir, 'lh_mOTS_words_SI_lingu_vs_color_emoji_t1.mat');
siLinT2 = loadFirstVar(siDir, 'lh_mOTS_words_SI_lingu_vs_color_emoji_t2.mat');

% One RT value per child. The rt files can hold more than one value per child
% (e.g. children x tasks); those are averaged. nSubj comes from the SI lingu files.
nSubj = numel(siLinT1);
fprintf('RT t1 raw size: %s | t2 raw size: %s\n', mat2str(size(rtT1)), mat2str(size(rtT2)));
rtT1 = toPerChild(rtT1, nSubj, 'RT t1');
rtT2 = toPerChild(rtT2, nSubj, 'RT t2');

% Seconds -> milliseconds
rtT1 = toMs(rtT1, 'RT t1');
rtT2 = toMs(rtT2, 'RT t2');

%% Reading scores
T = readtable(readingFile, ...
    'ReadVariableNames', false, 'TextType', 'string');
reading = parseReadingColumn(T{:, readingCol});
reading = reading(:);

%% Size check
nAll = numel(rtT1);
fprintf('N children (RT t1): %d\n', nAll);
fprintf('rtT2 %d | reading %d | SI lingu t1 %d | SI lingu t2 %d | SI loc %d\n', ...
    numel(rtT2), numel(reading), numel(siLinT1), numel(siLinT2), numel(siLoc));
fprintf('RT t1: mean %.0f ms (range %.0f-%.0f) | t2: mean %.0f ms (range %.0f-%.0f)\n', ...
    mean(rtT1,'omitnan'), min(rtT1), max(rtT1), ...
    mean(rtT2,'omitnan'), min(rtT2), max(rtT2));

idxAll = (1:nAll)';
idxLoc = setdiff(idxAll, excludeLoc);        % children with SI loc data
assert(numel(siLoc) == numel(idxLoc), ...
    'SI loc has %d values but %d children remain after excluding %s.', ...
    numel(siLoc), numel(idxLoc), mat2str(excludeLoc));

%% Define outcomes & predictors
col = @(v) v(:);
outcomes = struct( ...
    'name', {'RT t1','RT t2'}, ...
    'data', {col(rtT1), col(rtT2)});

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

%% Correlations: average RT (8 tests)
res = runCorrelations(outcomes, predictors, idxLoc, corrType);
fprintf('\n===== Average RT =====\n');
disp(res);

%% Task-split RT (stats only)
% Same 4 predictors, outcomes = RT per task (color / lingu) at t1 and t2
% -> 16 correlations. FDR / Bonferroni are applied within these 16 tests.
if doTaskSplit
    fprintf('\n===== Task-split RT =====\n');
    taskOutcomes = struct('name', taskRtNames, 'data', cell(size(taskRtNames)));
    for t = 1:numel(taskRtFiles)
        a = loadFirstVar(dataDir, taskRtFiles{t});
        fprintf('%s raw size: %s\n', taskRtNames{t}, mat2str(size(a)));
        a = toPerChild(a, nSubj, taskRtNames{t});
        a = toMs(a, taskRtNames{t});
        assert(numel(a) == nAll, '%s has %d children, expected %d.', taskRtNames{t}, numel(a), nAll);
        taskOutcomes(t).data = a;
        fprintf('%-12s: mean %.0f ms (range %.0f-%.0f)\n', taskRtNames{t}, ...
            mean(a,'omitnan'), min(a), max(a));
    end

    resTask = runCorrelations(taskOutcomes, predictors, idxLoc, corrType);
    disp(resTask);
end

%% Plots (4 figures, average RT only)
% One figure per predictor, RT t1 and t2 overlaid:
% CI band + regression line + open markers (circle = t1, triangle = t2).
if doPlots
    mk      = {'o', '^'};
    outTag  = 'rt_t1_t2';                           % both time points are overlaid in each figure
    yLabel  = 'Reaction time [ms]';

    % Same y-range in all 4 figures, rounded to 100 ms, with some headroom
    allRt = [rtT1; rtT2];
    yLims = [max(0, floor(min(allRt)/100)*100 - 100), ceil(max(allRt)/100)*100 + 100];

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

    figHandles = gobjects(1, numel(predictors));   % collected for the save block at the end
    figNames   = cell(1, numel(predictors));
    fprintf('\n===== Standardized betas (outcome ~ predictor) =====\n');

    for p = 1:numel(predictors)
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
            fprintf('%-8s vs %-24s: r = %6.3f, p = %.4f, N = %d | beta = %6.3f [%6.3f, %6.3f]\n', ...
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
% File names: corr_<ROI>_rt_t1_t2_vs_<predictor>_scatter.<ext>
%   predictor : reading_fluency | SI_loc_text | SI_lingu_t1_before_1st_grade | SI_lingu_t2_after_1st_grade
%   e.g. corr_mOTS_words_rt_t1_t2_vs_SI_loc_text_scatter.pdf
if saveFigs
    if ~exist(outputFolder, 'dir'), mkdir(outputFolder); end

    % --- figures ---
    if doPlots
        fprintf('\n===== Saving figures to %s =====\n', outputFolder);
        for p = 1:numel(predictors)
            fileBase = [figNames{p} '_scatter'];
            fh = figHandles(p);
            print(fh, fullfile(outputFolder, [fileBase '.tiff']), '-dtiff', '-r600');
            print(fh, fullfile(outputFolder, [fileBase '.jpg']),  '-djpeg', '-r600');
            print(fh, fullfile(outputFolder, [fileBase '.pdf']),  '-dpdf',  '-r600');
            fprintf('  %s\n', fileBase);
        end
    end

    % --- average-RT results table (one row per correlation, with the matching figure name) ---
    nP    = numel(predictors);
    nRes  = height(res);
    p_idx = mod((1:nRes)' - 1, nP) + 1;    % predictor index (1-4)
    res.Figure = strings(nRes, 1);
    for i = 1:nRes
        res.Figure(i) = string(sprintf('corr_%s_rt_t1_t2_vs_%s', ROI, predictors(p_idx(i)).tag));
    end
    resFile = fullfile(outputFolder, sprintf('corr_%s_rt_results_%s.csv', ROI, lower(corrType)));
    writetable(res, resFile);
    fprintf('Results table saved: %s\n', resFile);

    % --- task-split results table ---
    if doTaskSplit
        resTaskFile = fullfile(outputFolder, sprintf('corr_%s_rt_by_task_results_%s.csv', ROI, lower(corrType)));
        writetable(resTask, resTaskFile);
        fprintf('Task-split results table saved: %s\n', resTaskFile);
    end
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

function res = runCorrelations(outcomes, predictors, idxLoc, corrType)
    % Correlates every outcome with every predictor; returns a table with
    % uncorrected p, Bonferroni and Benjamini-Hochberg FDR across all tests.
    nO = numel(outcomes); nP = numel(predictors);
    rows = cell(nO*nP, 5); k = 0;
    for o = 1:nO
        for p = 1:nP
            y = outcomes(o).data(:);
            x = predictors(p).data(:);
            if predictors(p).useLocIdx, y = y(idxLoc); end
            assert(numel(x) == numel(y), 'Length mismatch: %s (%d) vs %s (%d)', ...
                predictors(p).name, numel(x), outcomes(o).name, numel(y));
            [r, pval] = corr(x, y, 'Type', corrType, 'Rows', 'complete');
            k = k + 1;
            rows(k,:) = {outcomes(o).name, predictors(p).name, sum(~isnan(x) & ~isnan(y)), r, pval};
        end
    end
    res = cell2table(rows, 'VariableNames', {'Outcome','Predictor','N','r','p_uncorr'});
    m = height(res);
    res.p_bonf = min(res.p_uncorr * m, 1);
    [ps, order] = sort(res.p_uncorr);
    q = ps .* m ./ (1:m)';
    q = flipud(cummin(flipud(q)));
    res.q_FDR = nan(m,1);
    res.q_FDR(order) = min(q, 1);
end

function v = toPerChild(v, nSubj, label)
    % Returns an nSubj x 1 vector with one (mean) value per child.
    %   nSubj x k matrix  -> mean across columns
    %   k x nSubj matrix  -> mean across rows
    %   vector of length k*nSubj -> assumed blocks of nSubj (all children for
    %     condition 1, then condition 2, ...), averaged across blocks
    sz = size(v);
    if isvector(v) && numel(v) == nSubj
        v = v(:);
        return
    elseif ismatrix(v) && sz(1) == nSubj
        fprintf('%s: %d x %d (children x conditions) -> mean across %d columns.\n', label, sz(1), sz(2), sz(2));
        v = mean(v, 2, 'omitnan');
    elseif ismatrix(v) && sz(2) == nSubj
        fprintf('%s: %d x %d (conditions x children) -> mean across %d rows.\n', label, sz(1), sz(2), sz(1));
        v = mean(v, 1, 'omitnan')';
    elseif isvector(v) && mod(numel(v), nSubj) == 0
        k = numel(v) / nSubj;
        warning(['%s is a vector of %d values (= %d x %d children). Assuming it is ' ...
                 'stacked by condition (all children for condition 1, then condition 2) ' ...
                 'and averaging. CHECK THIS ORDER in the file.'], label, numel(v), k, nSubj);
        v = mean(reshape(v(:), nSubj, k), 2, 'omitnan');
    else
        error('%s has size %s; cannot map it onto %d children.', label, mat2str(sz), nSubj);
    end
end

function v = toMs(v, label)
    % Converts seconds to milliseconds. Warns if the input already looks like ms
    % (median > 20 "s" would be an implausible RT), but converts as instructed.
    med = median(v, 'omitnan');
    if med > 20
        warning(['%s: median is %.1f before conversion, which looks like ms already. ' ...
                 'Converting anyway (x1000) - check the units in the file.'], label, med);
    end
    v = v * 1000;
end