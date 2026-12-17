%% emoji_accuracy_correlations.m
% Correlates the average accuracy (t1 and t2; emoji_t1_perf / emoji_t2_perf) with
%   - reading score (t2 word reading)
%   - SI loc words t1 (loc1, before first grade) and SI loc words (loc2, after first grade)
%                                     -> split-half ROI: children 4 and 16 missing (OTS-limbs: 4 and 11)
%   - SI lingu t1, SI lingu t2        (lingu vs color emoji)
% Runs the whole analysis for each ROI in ROIs (lh_pOTS_words, lh_mOTS_words, lh_OTS_limbs).
% Per ROI: 5 figures (accuracy t1/t2 overlaid) + 5 figures (t2 accuracy by task),
% one results table for average accuracy and one for task-split accuracy.
% At the end, combined tables over all ROIs are saved as well.
% Fixed x-axes: SI loc 0 to 0.3, SI lingu -0.2 to 0.2 (ticks every 0.1).
% CI bands / regression lines run across the full x-axis.
clear; clc; close all;

%% ---------------- Settings ----------------
ROIs         = {'lh_pOTS_words', 'lh_mOTS_words', 'lh_OTS_limbs'};   % used to build SI file names + output names
readingCol   = 3;              % 3 = t2 word reading
% Children missing from the SI files (positions in the full subject list).
% Defaults apply to every ROI; roiMissing overrides them per ROI.
defaultMissingLoc   = [4 16];  % no SI loc data
defaultMissingLingu = [];      % no SI lingu data
roiMissing = struct();
roiMissing.lh_OTS_limbs.lingu = 11;      % subject 11 has no OTS_limbs ROI
roiMissing.lh_OTS_limbs.loc   = [4 11];  % no split-half OTS-limbs ROI for sub-04 and sub-13 (loc1 + loc2)
corrType     = 'Pearson';      % 'Pearson' or 'Spearman' (plots use linear fits, so Pearson matches them)
doPlots      = true;           % average accuracy t1 / t2 figures (4 per ROI)
doTaskPlots  = true;           % t2 accuracy split by task figures (4 per ROI)
saveFigs     = true;           % save figures (tiff / jpg / pdf, 600 dpi) + results tables
closeAfterSave = true;         % close each ROI's figures after saving (avoids 20 open windows)
outputFolder = '/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/graphics';

% Fixed x-axes for the SI plots (limits + ticks). Reading keeps an automatic axis.
xLimLoc     = [0 0.3];        xTicksLoc   = 0:0.1:0.3;
xLimLocT1   = [-0.1 0.3];     xTicksLocT1 = -0.1:0.1:0.3;   % text SI before 1st grade can be negative
xLimLingu   = [-0.2 0.2];     xTicksLingu = -0.2:0.1:0.2;
xTickFormat = '%.1f';         % tick label format for the SI axes

baseDir = '/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/';
dataDir = fullfile(baseDir, 'newPreprocPipeline/alexiaCode/upload_clean_code/forgithub/data');  % accuracy files
siDir   = fullfile(baseDir, 'newPreprocPipeline/Betas_sems_extracted');                         % SI files

% SI file name patterns (%s = ROI name, e.g. lh_pOTS_words)
siLocT1Pattern = '%s_SI_words_vs_all_loc1.mat';   % text SI before first grade
siLocPattern   = '%s_SI_words_vs_all_loc2.mat';   % text SI after first grade
siLinT1Pattern = '%s_SI_lingu_vs_color_emoji_t1.mat';
siLinT2Pattern = '%s_SI_lingu_vs_color_emoji_t2.mat';

% Accuracy files (in dataDir). Check the exact names / extensions on disk.
accFileT1 = 'emoji_t1_perf.mat';
accFileT2 = 'emoji_t2_perf.mat';

% Accuracy separated by task (stats for all four; t2 ones are also plotted)
doTaskSplit   = true;
taskAccFiles  = {'emoji_t1_color_perf.mat', 'emoji_t1_lingu_perf.mat', ...
                 'emoji_t2_color_perf.mat', 'emoji_t2_lingu_perf.mat'};
taskAccNames  = {'Accuracy t1 color', 'Accuracy t1 lingu', ...
                 'Accuracy t2 color', 'Accuracy t2 lingu'};

%% ---------------- Colors (lighter = t1, darker = t2) ----------------
col_lingu1 = [ 72 188 188] / 255;   % Symbolic Language SI before first grade / t1
col_lingu2 = [  0 150 160] / 255;   % Symbolic Language SI after first grade  / t2
col_loc1   = [160 202 120] / 255;   % text (loc) SI, t1
col_loc2   = [ 94 179  66] / 255;   % text (loc) SI, t2
col_read1  = [190 190 190] / 255;   % reading score, t1 (light grey)
col_read2  = [ 90  90  90] / 255;   % reading score, t2 (dark grey)

% Task-split figures (t2 only)
col_taskColor = [145 105  63] / 255;   % color task (brown)
col_taskLingu = col_lingu2;            % lingu task (dark teal, same as SI lingu t2)
taskMarkers   = {'^', '^'};            % triangles = t2 (tasks told apart by color)
showTaskLegend = false;                % true = add a "Color task / Lingu task" legend

%% ---------------- Load ROI-independent data ----------------
% Each .mat is loaded into a struct and the first variable is taken, so the
% script does not depend on the variable names stored inside the files.
accT1 = loadFirstVar(dataDir, accFileT1);
accT2 = loadFirstVar(dataDir, accFileT2);

% nSubj = values in the first ROI's SI lingu t1 file + children missing from it
[~, missLin1] = getMissing(roiMissing, ROIs{1}, defaultMissingLoc, defaultMissingLingu);
nSubj = numel(loadFirstVar(siDir, sprintf(siLinT1Pattern, ROIs{1}))) + numel(missLin1);
fprintf('accuracy t1 raw size: %s | t2 raw size: %s\n', mat2str(size(accT1)), mat2str(size(accT2)));
accT1 = toPerChild(accT1, nSubj, 'accuracy t1');
accT2 = toPerChild(accT2, nSubj, 'accuracy t2');

% Accuracy as % : if stored as proportions (0-1), convert to 0-100
accT1 = toPercent(accT1, 'accuracy t1');
accT2 = toPercent(accT2, 'accuracy t2');

% Reading scores
T = readtable(fullfile(baseDir, 'behavioral', 'readingscore_final.xlsx'), ...
    'ReadVariableNames', false, 'TextType', 'string');
reading = parseReadingColumn(T{:, readingCol});
reading = reading(:);

nAll   = numel(accT1);
idxAll = (1:nAll)';
fprintf('N children (accuracy t1): %d | accT2 %d | reading %d\n', nAll, numel(accT2), numel(reading));
fprintf('Accuracy t1: mean %.1f %% (range %.1f-%.1f) | t2: mean %.1f %% (range %.1f-%.1f)\n', ...
    mean(accT1,'omitnan'), min(accT1), max(accT1), ...
    mean(accT2,'omitnan'), min(accT2), max(accT2));

col = @(v) v(:);
outcomes = struct( ...
    'name', {'Accuracy t1','Accuracy t2'}, ...
    'data', {col(accT1), col(accT2)});

% Task-split accuracy (also ROI-independent)
if doTaskSplit || doTaskPlots
    fprintf('\n===== Task-split accuracy =====\n');
    taskOutcomes = struct('name', taskAccNames, 'data', cell(size(taskAccNames)));
    for t = 1:numel(taskAccFiles)
        a = loadFirstVar(dataDir, taskAccFiles{t});
        fprintf('%s raw size: %s\n', taskAccNames{t}, mat2str(size(a)));
        a = toPerChild(a, nSubj, taskAccNames{t});
        a = toPercent(a, taskAccNames{t});
        assert(numel(a) == nAll, '%s has %d children, expected %d.', taskAccNames{t}, numel(a), nAll);
        taskOutcomes(t).data = a;
        fprintf('%-18s: mean %.1f %% (range %.1f-%.1f)\n', taskAccNames{t}, ...
            mean(a,'omitnan'), min(a), max(a));
    end
end

if saveFigs && ~exist(outputFolder, 'dir'), mkdir(outputFolder); end

yLabel = 'Accuracy [%]';
yLims  = [0 100];                                   % accuracy capped at 100 %

allRes     = table();                               % combined over ROIs
allResTask = table();

%% ================= Loop over ROIs =================
for iR = 1:numel(ROIs)
    ROI = ROIs{iR};
    fprintf('\n\n#################### ROI: %s ####################\n', ROI);

    %% ---------- Load SI data for this ROI ----------
    siLocT1 = loadFirstVar(siDir, sprintf(siLocT1Pattern, ROI));
    siLoc   = loadFirstVar(siDir, sprintf(siLocPattern,   ROI));
    siLinT1 = loadFirstVar(siDir, sprintf(siLinT1Pattern, ROI));
    siLinT2 = loadFirstVar(siDir, sprintf(siLinT2Pattern, ROI));

    % Which children each SI file covers (SI values are in the same order as idxLin / idxLocR)
    [missLoc, missLin] = getMissing(roiMissing, ROI, defaultMissingLoc, defaultMissingLingu);
    idxLin  = setdiff(idxAll, missLin);
    idxLocR = setdiff(idxAll, missLoc);

    fprintf('SI lingu t1 %d | SI lingu t2 %d | SI loc t1 %d | SI loc t2 %d | missing lingu %s | missing loc %s\n', ...
        numel(siLinT1), numel(siLinT2), numel(siLocT1), numel(siLoc), mat2str(missLin), mat2str(missLoc));
    assert(numel(siLinT1) == numel(idxLin) && numel(siLinT2) == numel(idxLin), ...
        '%s: SI lingu has %d / %d values but %d children remain after excluding %s.', ...
        ROI, numel(siLinT1), numel(siLinT2), numel(idxLin), mat2str(missLin));
    assert(numel(siLoc) == numel(idxLocR) && numel(siLocT1) == numel(idxLocR), ...
        '%s: SI loc t1 / t2 have %d / %d values but %d children remain after excluding %s.', ...
        ROI, numel(siLocT1), numel(siLoc), numel(idxLocR), mat2str(missLoc));

    %% ---------- Define predictors ----------
    % 'idx' = children (positions in the full list) the predictor values belong to;
    % the outcome is subset to those children for each correlation.
    % 'xLim' / 'xTicks' -> fixed x-axis; empty = automatic (data range + 5%).
    predictors = struct( ...
        'name',      {'Reading performance (t2)','SI loc words t1','SI loc words','SI lingu t1','SI lingu t2'}, ...
        'tag',       {'reading_fluency','SI_loc_text_t1_before_1st_grade','SI_loc_text', ...
                      'SI_lingu_t1_before_1st_grade','SI_lingu_t2_after_1st_grade'}, ...
        'xlabel',    {'Reading fluency [%tile]', ...
                      'Text SI before first grade [AU]', ...
                      'Text SI after first grade [AU]', ...
                      'Symbolic Language SI before 1st grade [AU]', ...
                      'Symbolic Language SI after 1st grade [AU]'}, ...
        'colors',    {[col_read1; col_read2], [col_loc1; col_loc2], [col_loc1; col_loc2], ...
                      [col_lingu1; col_lingu2], [col_lingu1; col_lingu2]}, ...
        'data',      {col(reading), col(siLocT1), col(siLoc), col(siLinT1), col(siLinT2)}, ...
        'idx',       {idxAll, idxLocR, idxLocR, idxLin, idxLin}, ...
        'xLim',      {[], xLimLocT1,   xLimLoc,   xLimLingu,   xLimLingu}, ...
        'xTicks',    {[], xTicksLocT1, xTicksLoc, xTicksLingu, xTicksLingu});
    nP = numel(predictors);

    %% ---------- Correlations: average accuracy (10 tests, FDR within ROI) ----------
    res = runCorrelations(outcomes, predictors, corrType);
    res = addvars(res, repmat(string(ROI), height(res), 1), 'Before', 1, 'NewVariableNames', 'ROI');
    disp(res);

    %% ---------- Correlations: task-split accuracy (20 tests, FDR within ROI) ----------
    if doTaskSplit
        resTask = runCorrelations(taskOutcomes, predictors, corrType);
        resTask = addvars(resTask, repmat(string(ROI), height(resTask), 1), 'Before', 1, 'NewVariableNames', 'ROI');
        disp(resTask);
    end

    %% ---------- Plot setup ----------
    figHandles = gobjects(0);
    figNames   = {};

    if doPlots || doTaskPlots
        % Warn if any data point falls outside a fixed x-axis (it would not be visible)
        for p = 1:nP
            lim = predictors(p).xLim;
            if isempty(lim), continue; end
            d    = predictors(p).data;
            nOut = sum(d < lim(1) | d > lim(2));
            if nOut > 0
                warning('%s - %s: %d value(s) outside the x-axis [%g %g] (data range %.3f to %.3f) - not shown.', ...
                    ROI, predictors(p).name, nOut, lim(1), lim(2), min(d), max(d));
            end
        end
    end

    %% ---------- Plots: average accuracy t1 / t2 (5 figures) ----------
    if doPlots
        fprintf('\n===== %s | Standardized betas: average accuracy (outcome ~ predictor) =====\n', ROI);
        for p = 1:nP
            [xs, ys, mdl] = fitSeries(predictors(p), outcomes, corrType);
            xx = lineRange(predictors(p), xs);
            fh = drawCorrFigure(xs, ys, mdl, predictors(p).colors, {'o','^'}, ...
                xx, predictors(p), yLabel, yLims, xTickFormat, {});
            set(fh, 'Name', sprintf('%s | accuracy t1/t2 vs %s', ROI, predictors(p).name));
            figHandles(end+1) = fh; %#ok<SAGROW>
            figNames{end+1} = sprintf('corr_%s_accuracy_t1_t2_vs_%s', ROI, predictors(p).tag); %#ok<SAGROW>
        end
    end

    %% ---------- Plots: t2 accuracy split by task (5 figures) ----------
    if doTaskPlots
        iCol = find(strcmp(taskAccNames, 'Accuracy t2 color'));
        iLin = find(strcmp(taskAccNames, 'Accuracy t2 lingu'));
        t2Tasks  = taskOutcomes([iCol iLin]);
        taskCols = [col_taskColor; col_taskLingu];
        if showTaskLegend, legNames = {'Color task', 'Lingu task'}; else, legNames = {}; end

        fprintf('\n===== %s | Standardized betas: t2 accuracy by task (outcome ~ predictor) =====\n', ROI);
        for p = 1:nP
            [xs, ys, mdl] = fitSeries(predictors(p), t2Tasks, corrType);
            xx = lineRange(predictors(p), xs);
            fh = drawCorrFigure(xs, ys, mdl, taskCols, taskMarkers, ...
                xx, predictors(p), 'Accuracy after 1st grade [%]', yLims, xTickFormat, legNames);
            set(fh, 'Name', sprintf('%s | t2 accuracy by task vs %s', ROI, predictors(p).name));
            figHandles(end+1) = fh; %#ok<SAGROW>
            figNames{end+1} = sprintf('corr_%s_accuracy_t2_by_task_vs_%s', ROI, predictors(p).tag); %#ok<SAGROW>
        end
    end

    %% ---------- Save figures & results for this ROI ----------
    % File names: corr_<ROI>_<outcome>_vs_<predictor>_scatter.<ext>
    %   e.g. corr_lh_pOTS_words_accuracy_t2_by_task_vs_SI_loc_text_scatter.pdf
    % Figure column: res rows are ordered outcome-major (all predictors for
    % outcome 1, then outcome 2), so the predictor index cycles 1..nP.
    p_idx = mod((1:height(res))' - 1, nP) + 1;
    res.Figure = strings(height(res), 1);
    for i = 1:height(res)
        res.Figure(i) = string(sprintf('corr_%s_accuracy_t1_t2_vs_%s', ROI, predictors(p_idx(i)).tag));
    end

    if saveFigs
        if ~isempty(figHandles)
            fprintf('\n===== Saving %s figures to %s =====\n', ROI, outputFolder);
            for f = 1:numel(figHandles)
                fileBase = [figNames{f} '_scatter'];
                fh = figHandles(f);
                print(fh, fullfile(outputFolder, [fileBase '.tiff']), '-dtiff', '-r600');
                print(fh, fullfile(outputFolder, [fileBase '.jpg']),  '-djpeg', '-r600');
                print(fh, fullfile(outputFolder, [fileBase '.pdf']),  '-dpdf',  '-r600');
                fprintf('  %s\n', fileBase);
            end
        end

        resFile = fullfile(outputFolder, sprintf('corr_%s_accuracy_results_%s.csv', ROI, lower(corrType)));
        writetable(res, resFile);
        fprintf('Results table saved: %s\n', resFile);

        if doTaskSplit
            resTaskFile = fullfile(outputFolder, sprintf('corr_%s_accuracy_by_task_results_%s.csv', ROI, lower(corrType)));
            writetable(resTask, resTaskFile);
            fprintf('Task-split results table saved: %s\n', resTaskFile);
        end

        if closeAfterSave && ~isempty(figHandles), close(figHandles); end
    end

    allRes = [allRes; res]; %#ok<AGROW>
    if doTaskSplit, allResTask = [allResTask; resTask]; end %#ok<AGROW>
end

%% ---------------- Combined tables over ROIs ----------------
% p_bonf / q_FDR above are corrected within each ROI. The *_acrossROIs columns
% correct across all tests of all ROIs (use these if you report both ROIs together).
allRes     = addAcrossCorrection(allRes);
fprintf('\n===== All ROIs: average accuracy =====\n');
disp(allRes);
if doTaskSplit
    allResTask = addAcrossCorrection(allResTask);
    fprintf('\n===== All ROIs: task-split accuracy =====\n');
    disp(allResTask);
end

if saveFigs
    writetable(allRes, fullfile(outputFolder, sprintf('corr_allROIs_accuracy_results_%s.csv', lower(corrType))));
    if doTaskSplit
        writetable(allResTask, fullfile(outputFolder, sprintf('corr_allROIs_accuracy_by_task_results_%s.csv', lower(corrType))));
    end
    fprintf('Combined tables saved to %s\n', outputFolder);
end

%% ---------------- Local functions ----------------
function v = loadFirstVar(dataDir, fname)
    fpath = fullfile(dataDir, fname);
    assert(exist(fpath, 'file') == 2, 'File not found: %s', fpath);
    S  = load(fpath);
    fn = fieldnames(S);
    if numel(fn) > 1
        warning('%s contains %d variables; using "%s".', fname, numel(fn), fn{1});
    end
    v = S.(fn{1});
end

function [missLoc, missLin] = getMissing(roiMissing, ROI, defLoc, defLin)
    % Children missing from this ROI's SI loc / SI lingu files (defaults unless overridden).
    missLoc = defLoc; missLin = defLin;
    if isfield(roiMissing, ROI)
        s = roiMissing.(ROI);
        if isfield(s, 'loc'),   missLoc = s.loc;   end
        if isfield(s, 'lingu'), missLin = s.lingu; end
    end
    missLoc = missLoc(:)'; missLin = missLin(:)';
end

function res = addAcrossCorrection(res)
    % Bonferroni and BH-FDR across all rows of a combined (multi-ROI) table.
    m = height(res);
    res.p_bonf_acrossROIs = min(res.p_uncorr * m, 1);
    [ps, order] = sort(res.p_uncorr);
    q = ps .* m ./ (1:m)';
    q = flipud(cummin(flipud(q)));
    res.q_FDR_acrossROIs = nan(m,1);
    res.q_FDR_acrossROIs(order) = min(q, 1);
end

function [xs, ys, mdl] = fitSeries(pred, outs, corrType)
    % Fits outcome ~ predictor for each outcome in outs and prints r, p, N and
    % the standardized beta with its 95% CI.
    n = numel(outs);
    xs = cell(1,n); ys = cell(1,n); mdl = cell(1,n);
    for s = 1:n
        x = pred.data(:);
        y = outs(s).data(:);
        y = y(pred.idx);

        ok = ~isnan(x) & ~isnan(y);
        x = x(ok); y = y(ok);
        xs{s} = x; ys{s} = y;

        [r, pval] = corr(x, y, 'Type', corrType);
        mdl{s}    = fitlm(x, y);

        xz = (x - mean(x)) / std(x);
        yz = (y - mean(y)) / std(y);
        mz = fitlm(xz, yz);
        ci = coefCI(mz);
        fprintf('%-18s vs %-24s: r = %6.3f, p = %.4f, N = %d | beta = %6.3f [%6.3f, %6.3f]\n', ...
            outs(s).name, pred.name, r, pval, numel(x), ...
            mz.Coefficients.Estimate(2), ci(2,1), ci(2,2));
    end
end

function xx = lineRange(pred, xs)
    % x-range for regression lines / CI bands: the full width of the x-axis.
    % Fixed axis (SI) -> edge to edge; automatic axis -> data range + 5%.
    if ~isempty(pred.xLim)
        xLo = pred.xLim(1);
        xHi = pred.xLim(2);
    else
        allx = vertcat(xs{:});
        pad  = 0.05 * (max(allx) - min(allx));
        xLo  = min(allx) - pad;
        xHi  = max(allx) + pad;
    end
    xx = linspace(xLo, xHi, 200)';
end

function fh = drawCorrFigure(xs, ys, mdl, cols, mk, xx, pred, yLabel, yLims, xTickFormat, legNames)
    % Overlays one series per cell of xs/ys: CI band + regression line + open markers.
    % cols(s,:) and mk{s} set the color and marker of series s.
    n  = numel(xs);
    fh = figure('Color', 'w'); hold on
    % CI bands
    for s = 1:n
        [~, yci] = predict(mdl{s}, xx, 'Alpha', 0.05);
        fill([xx; flipud(xx)], [yci(:,1); flipud(yci(:,2))], cols(s,:), ...
            'FaceAlpha', 0.15, 'EdgeColor', 'none', 'HandleVisibility', 'off');
    end
    % Regression lines
    for s = 1:n
        plot(xx, predict(mdl{s}, xx), 'Color', cols(s,:), 'LineWidth', 2.5, ...
            'HandleVisibility', 'off');
    end
    % Markers (on top)
    hm = gobjects(1, n);
    for s = 1:n
        hm(s) = plot(xs{s}, ys{s}, mk{s}, 'MarkerSize', 7, ...
            'MarkerEdgeColor', cols(s,:), 'MarkerFaceColor', 'none', ...
            'LineWidth', 1.2, 'LineStyle', 'none');
    end

    % Formatting
    xlabel(pred.xlabel, 'FontSize', 16, 'FontWeight', 'bold')
    ylabel(yLabel,      'FontSize', 16, 'FontWeight', 'bold')
    if ~isempty(pred.xLim)
        xlim(pred.xLim)
        xticks(pred.xTicks)
        xticklabels(compose(xTickFormat, pred.xTicks))
    else
        xlim([xx(1) xx(end)])
    end
    ylim(yLims)
    set(gca, 'FontSize', 14, 'LineWidth', 1.5, 'TickDir', 'out')
    box off
    pbaspect([1.2 1 1])

    if ~isempty(legNames)
        legend(hm, legNames, 'Location', 'best', 'Box', 'off', 'FontSize', 12);
    end
end

function res = runCorrelations(outcomes, predictors, corrType)
    % Correlates every outcome with every predictor; returns a table with
    % uncorrected p, Bonferroni and Benjamini-Hochberg FDR across all tests.
    nO = numel(outcomes); nP = numel(predictors);
    rows = cell(nO*nP, 5); k = 0;
    for o = 1:nO
        for p = 1:nP
            y = outcomes(o).data(:);
            x = predictors(p).data(:);
            y = y(predictors(p).idx);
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
    % Returns an nSubj x 1 vector with one (mean) accuracy value per child.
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

function v = toPercent(v, label)
    % Converts proportions (0-1) to percent; leaves values already in % untouched.
    if max(v, [], 'omitnan') <= 1
        fprintf('%s looks like a proportion (max <= 1) -> multiplied by 100.\n', label);
        v = v * 100;
    end
end