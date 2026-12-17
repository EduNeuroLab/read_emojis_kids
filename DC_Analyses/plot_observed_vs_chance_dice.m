%%% Bar graphs of observed and chance Dice — Experiment 2 (symbolic language / emoji task)
%
% Plots the observed Dice coefficient (bars, mean +/- SE) together with the
% chance Dice coefficient (red dots, mean +/- SE) between a base ROI and its
% comparison ROIs. Also prints one-tailed paired t-tests (observed > chance).
%
% Labels: lingu = language task; t1 = before, t2 = after first grade
%
% Input:  <base ROI>_overlap_Dice_results.mat from compute_dice_vs_chance.m
% Output: one figure per base ROI saved as .pdf, .jpg, .png;
%         t-test tables printed to the command window
%
% Makes the figures for all base ROIs in one run — see plotROIs below.

%% USER SETTINGS
% Directory containing the results of compute_dice_vs_chance.m
% (figures are saved here as well)
outDir = 'path/to/your/results/output_DC';

% Base ROIs to plot
% OPTIONS: mOTS_words | pOTS_words | mOTS_lingu_t1 | mOTS_limbs_t1
plotROIs = {'mOTS_words', 'pOTS_words', 'mOTS_lingu_t1', 'mOTS_limbs_t1'};

%% Make one figure per base ROI
for f = 1:numel(plotROIs)

    %% Figure settings for this base ROI
    % bars: comparison ROI, axis label (in plotting order)
    switch plotROIs{f}
        case 'mOTS_words'
            baseName = 'mOTS_word_overlap_DC_chance';
            bars = {
                'lh_mOTS_lingu_t1', 'mOTS_lingu_t1'
                'lh_mOTS_lingu_t2', 'mOTS_lingu_t2'
                'lh_mFus_faces_t1', 'mFus_faces_t1'
                'lh_mFus_faces',    'mFus_faces_t2'
                'lh_mOTS_limbs_t1', 'mOTS_limbs_t1'
                'lh_OTS_limbs',     'OTS_limbs'
            };

        case 'pOTS_words'
            baseName = 'pOTS_word_overlap_DC_chance';
            bars = {
                'lh_mOTS_lingu_t1', 'mOTS_lingu_t1'
                'lh_mOTS_lingu_t2', 'mOTS_lingu_t2'
                'lh_pFus_faces_t1', 'pFus_faces_t1'
                'lh_pFus_faces',    'pFus_faces_t2'
                'lh_mOTS_limbs_t1', 'mOTS_limbs_t1'
                'lh_OTS_limbs',     'OTS_limbs'
            };

        case 'mOTS_lingu_t1'
            baseName = 'mOTS_lingu_t1_overlap_DC_chance';
            bars = {
                'lh_mOTS_lingu_t2', 'mOTS_lingu_t2'
                'lh_mOTS_limbs_t1', 'mOTS_limbs_t1'
                'lh_OTS_limbs',     'OTS_limbs'
            };

        case 'mOTS_limbs_t1'
            baseName = 'mOTS_limbs_t1_overlap_DC_chance';
            bars = {
                'lh_OTS_limbs',     'OTS_limbs'
            };

        otherwise
            error('No figure settings defined for %s.', plotROIs{f});
    end

    roiNames = bars(:, 2)';

    %% Load results
    S = load(fullfile(outDir, [plotROIs{f} '_overlap_Dice_results.mat']));

    % Select columns by ROI name, so bars and labels always match
    [found, cols] = ismember(bars(:, 1), S.pairs(:, 1));
    assert(all(found), 'Not all ROIs were found in the results for %s.', ...
        plotROIs{f});

    % Rows = subjects, columns = comparison ROIs
    diceObserved = S.diceObserved(:, cols);
    diceChance   = S.diceChance(:, cols);

    %% Group stats and one-tailed paired t-tests (observed > chance)
    nROI = numel(roiNames);
    meanObserved = NaN(1, nROI);
    seObserved   = NaN(1, nROI);
    meanChance   = NaN(1, nROI);
    seChance     = NaN(1, nROI);
    nSubjects    = zeros(1, nROI);
    pValue       = NaN(1, nROI);
    tStat        = NaN(1, nROI);
    df           = NaN(1, nROI);

    for r = 1:nROI
        obs = diceObserved(:, r);
        ch  = diceChance(:, r);

        % Keep only subjects with both measurements
        valid = ~isnan(obs) & ~isnan(ch);
        obs = obs(valid);
        ch  = ch(valid);

        nSubjects(r) = numel(obs);

        if nSubjects(r) < 2
            warning('ROI %s has fewer than two paired observations.', roiNames{r});
            continue
        end

        meanObserved(r) = mean(obs);
        seObserved(r)   = std(obs) / sqrt(nSubjects(r));
        meanChance(r)   = mean(ch);
        seChance(r)     = std(ch) / sqrt(nSubjects(r));

        [~, pValue(r), ~, stats] = ttest(obs, ch, 'Tail', 'right');
        tStat(r) = stats.tstat;
        df(r)    = stats.df;
    end

    results = table(roiNames(:), nSubjects(:), meanObserved(:), seObserved(:), ...
        meanChance(:), seChance(:), tStat(:), df(:), pValue(:), ...
        'VariableNames', {'ROI', 'N', 'ObservedMean', 'ObservedSE', ...
        'ChanceMean', 'ChanceSE', 'tStatistic', 'DegreesOfFreedom', 'pValue'});
    fprintf('\nBase ROI: %s\n', plotROIs{f});
    disp(results);

    %% Figure
    fig = figure('Color', 'w');
    bar(1:nROI, meanObserved, 'FaceColor', [0.65 0.75 0.9]);
    hold on;

    % Observed SE
    errorbar(1:nROI, meanObserved, seObserved, 'k.', ...
        'LineWidth', 1.2, 'CapSize', 10);

    % Chance mean (red dot) and chance SE (red error bar)
    errorbar(1:nROI, meanChance, seChance, 'ro', ...
        'LineWidth', 1.5, 'CapSize', 10, 'MarkerFaceColor', 'r');

    %% Axes styling
    set(gca, 'XTick', 1:nROI, 'XTickLabel', roiNames, ...
        'TickLabelInterpreter', 'none');  % show underscores as typed
    xtickangle(30);
    ylabel('Dice coefficient');
    legend({'Observed mean', 'Observed SE', 'Chance mean \pm SE'}, ...
        'Location', 'best');
    title('Observed and chance Dice coefficients by ROI');
    box off;
    hold off;

    %% Save figure as pdf, jpg and png
    exportgraphics(fig, fullfile(outDir, [baseName '.pdf']), 'ContentType', 'vector');
    exportgraphics(fig, fullfile(outDir, [baseName '.jpg']), 'Resolution', 300);
    exportgraphics(fig, fullfile(outDir, [baseName '.png']), 'Resolution', 300);
end
