%%% Bar graphs of delta Dice (observed - chance) — Experiment 2 (symbolic language / emoji task)
%
% Plots the overlap beyond chance (delta DC = observed DC - chance DC)
% between a base ROI and its comparison ROIs: group mean +/- SEM with
% individual subject dots. Bar color = comparison ROI, stripe color = base
% ROI. Also prints one-tailed, one-sample t-tests of delta DC against 0.
%
% Labels: t1 = before, t2 = after first grade
%         mOTS-lang / mOTS-symL = language-task ROI (lh_mOTS_lingu)
%
% Input:  <base ROI>_overlap_Dice_results.mat from compute_dice_vs_chance.m
% Output: one figure per base ROI saved as .pdf, .png, .jpg;
%         t-test tables printed to the command window
%
% Makes the figures for all base ROIs in one run — see plotROIs below.

%% USER SETTINGS
% Directory containing the results of compute_dice_vs_chance.m
% (figures are saved here as well)
outDir = 'path/to/your/results/output_DC';

% Base ROIs to plot
% OPTIONS: mOTS_words | pOTS_words | mOTS_lingu_t1 | mOTS_lingu_t2
plotROIs = {'mOTS_words', 'pOTS_words', 'mOTS_lingu_t1', 'mOTS_lingu_t2'};

%% Make one figure per base ROI
for f = 1:numel(plotROIs)

    %% Figure settings for this base ROI
    % bars: comparison ROI, axis label, bar color (in plotting order)
    switch plotROIs{f}
        case 'mOTS_words'
            baseName     = 'mOTS_DC_chance_against_observed';
            stripeColor  = [1 153 8] / 255;
            fontSize     = [];   % [] = MATLAB default
            edgeAlpha    = 0.6;
            outlineWidth = 1.8;
            bars = {
                'lh_mOTS_lingu_t1', 'mOTS-lang-t1',  [ 72 188 188]
                'lh_mOTS_lingu_t2', 'mOTS-lang-t2',  [  0 150 160]
                'lh_mOTS_limbs_t1', 'OTS-limbs-t1',  [251 188 125]
                'lh_OTS_limbs',     'OTS-limbs-t2',  [233 105   0]
                'lh_mFus_faces_t1', 'mFus-faces-t1', [246 220 135]
                'lh_mFus_faces',    'mFus-faces-t2', [202 155  35]
            };

        case 'pOTS_words'
            baseName     = 'pOTS_DC_chance_against_observed';
            stripeColor  = [11 84 11] / 255;
            fontSize     = 14;
            edgeAlpha    = 0.6;
            outlineWidth = 1.5;
            bars = {
                'lh_mOTS_lingu_t1', 'mOTS-symL-t1',  [ 72 188 188]
                'lh_mOTS_lingu_t2', 'mOTS-symL-t2',  [  0 150 160]
                'lh_mOTS_limbs_t1', 'OTS-limbs-t1',  [251 188 125]
                'lh_OTS_limbs',     'OTS-limbs-t2',  [233 105   0]
                'lh_pFus_faces_t1', 'pFus-faces-t1', [246 220 135]
                'lh_pFus_faces',    'pFus-faces-t2', [202 155  35]
            };

        case 'mOTS_lingu_t1'
            baseName     = 'mOTS_lingu_t1_DC_chance_against_observed';
            stripeColor  = [0 150 160] / 255;
            fontSize     = [];
            edgeAlpha    = 0.9;
            outlineWidth = 1.5;
            bars = {
                'lh_mOTS_words',    'mOTS-words',    [  1 153   8]
                'lh_mOTS_lingu_t2', 'mOTS-symL-t2',  [ 72 188 188]
                'lh_mOTS_limbs_t1', 'OTS-limbs-t1',  [251 188 125]
                'lh_OTS_limbs',     'OTS-limbs-t2',  [233 105   0]
                'lh_mFus_faces_t1', 'mFus-faces-t1', [246 220 135]
                'lh_mFus_faces',    'mFus-faces-t2', [202 155  35]
            };

        case 'mOTS_lingu_t2'
            baseName     = 'mOTS_lingu_t2_DC_chance_against_observed';
            stripeColor  = [0 150 160] / 255;
            fontSize     = [];
            edgeAlpha    = 0.9;
            outlineWidth = 1.5;
            bars = {
                'lh_mOTS_words',    'mOTS-words',    [  1 153   8]
                'lh_mOTS_lingu_t1', 'mOTS-symL-t1',  [ 72 188 188]
                'lh_mOTS_limbs_t1', 'OTS-limbs-t1',  [251 188 125]
                'lh_OTS_limbs',     'OTS-limbs-t2',  [233 105   0]
                'lh_mFus_faces_t1', 'mFus-faces-t1', [246 220 135]
                'lh_mFus_faces',    'mFus-faces-t2', [202 155  35]
            };

        otherwise
            error('No figure settings defined for %s.', plotROIs{f});
    end

    roiNames  = bars(:, 2)';
    roiColors = cell2mat(bars(:, 3)) / 255;

    %% Load results and calculate delta DC
    S = load(fullfile(outDir, [plotROIs{f} '_overlap_Dice_results.mat']));

    % Select columns by ROI name, so bars and labels always match
    [found, cols] = ismember(bars(:, 1), S.pairs(:, 1));
    assert(all(found), 'Not all ROIs were found in the results for %s.', ...
        plotROIs{f});

    % Rows = subjects, columns = comparison ROIs
    D = S.diceObserved(:, cols) - S.diceChance(:, cols);

    % Group mean and standard error, ignoring missing ROIs
    n   = sum(~isnan(D), 1);
    mu  = mean(D, 1, 'omitnan');
    sem = std(D, 0, 1, 'omitnan') ./ sqrt(n);

    %% Figure
    figure;
    b = bar(mu);
    b.FaceColor = 'flat';
    b.CData = roiColors;
    b.EdgeColor = 'none';

    hold on;

    yline(0, '--');
    xticks(1:numel(roiNames));
    xticklabels(roiNames);
    xtickangle(45);

    ax = gca;
    if ~isempty(fontSize)
        ax.FontSize = fontSize;
    end
    ylabel('ΔDC [AU]', 'FontSize', 16);

    box off;
    ylim([-0.4 0.8]);
    yticks(-0.4:0.2:0.8);

    %% Stripes
    % Finalize axes size and limits before calculating stripe geometry
    drawnow;
    ax = gca;
    ax.Units = 'pixels';
    axPos = ax.Position;
    xl = xlim(ax);
    yl = ylim(ax);
    axis(ax, 'manual');

    % Keep stripes at a consistent angle and spacing on screen
    slope = (diff(yl) / axPos(4)) * (axPos(3) / diff(xl));
    spacingPixels = 12;  % increase for wider gaps; decrease for closer stripes
    step = 2 * spacingPixels * sqrt(2) * diff(yl) / axPos(4);

    for j = 1:numel(mu)
        if isnan(mu(j)) || mu(j) == 0
            continue
        end

        xLeft   = b.XData(j) - b.BarWidth/2;
        xRight  = b.XData(j) + b.BarWidth/2;
        yBottom = min(0, mu(j));
        yTop    = max(0, mu(j));

        intercepts = [ ...
            yBottom - slope*xLeft, yBottom - slope*xRight, ...
            yTop    - slope*xLeft, yTop    - slope*xRight];

        for c = min(intercepts):step:max(intercepts)
            % Intersections with the bar's four edges
            pts = [ ...
                xLeft,  slope*xLeft  + c; ...
                xRight, slope*xRight + c; ...
                (yBottom - c)/slope, yBottom; ...
                (yTop    - c)/slope, yTop];

            inside = pts(:,1) >= xLeft & pts(:,1) <= xRight & ...
                     pts(:,2) >= yBottom & pts(:,2) <= yTop;
            pts = unique(pts(inside,:), 'rows');

            if size(pts,1) >= 2
                plot(pts(1:2,1), pts(1:2,2), '-', ...
                    'Color', stripeColor, 'LineWidth', 4);
            end
        end
    end

    %% Individual subject dots (darker shade of each bar color)
    rng(1);  % keep jitter positions consistent across runs
    jitterWidth  = 0.06;
    dotDarkening = 0.7;

    for j = 1:numel(mu)
        valid = ~isnan(D(:, j));
        subjectValues = D(valid, j);
        jitter = (rand(sum(valid), 1) - 0.7) * 2 * jitterWidth;

        dotColor = b.CData(j, :) * dotDarkening;

        scatter(j + jitter, subjectValues, 55, ...
            'MarkerFaceColor', dotColor, ...
            'MarkerEdgeColor', dotColor, ...
            'MarkerFaceAlpha', 0.6, ...
            'MarkerEdgeAlpha', edgeAlpha);
    end

    %% Error bars and bar outlines on top
    errorbar(1:numel(mu), mu, sem, 'k.', 'LineWidth', 2);

    for j = 1:numel(mu)
        if isnan(mu(j))
            continue
        end

        xLeft   = b.XData(j) - b.BarWidth/2;
        xRight  = b.XData(j) + b.BarWidth/2;
        yBottom = min(0, mu(j));
        yTop    = max(0, mu(j));

        plot([xLeft xRight xRight xLeft xLeft], ...
             [yBottom yBottom yTop yTop yBottom], ...
             'k-', 'LineWidth', outlineWidth);
    end

    pbaspect([1.5 1.5 1]);

    %% Save figure as pdf, png and jpg
    exportgraphics(gcf, fullfile(outDir, [baseName '.pdf']), ...
        'ContentType', 'vector');
    exportgraphics(gcf, fullfile(outDir, [baseName '.png']), ...
        'Resolution', 600);
    exportgraphics(gcf, fullfile(outDir, [baseName '.jpg']), ...
        'Resolution', 600);

    %% One-tailed, one-sample t-tests of delta DC against 0
    nROI = size(D, 2);
    N    = zeros(nROI, 1);
    t    = NaN(nROI, 1);
    df   = NaN(nROI, 1);
    p    = NaN(nROI, 1);
    CIlo = NaN(nROI, 1);
    CIhi = NaN(nROI, 1);

    for j = 1:nROI
        x = D(:, j);
        x = x(isfinite(x));  % exclude NaN and Inf
        N(j) = numel(x);

        if N(j) >= 2
            [~, p(j), ci, stats] = ttest(x, 0, 'Tail', 'right');
            t(j)    = stats.tstat;
            df(j)   = stats.df;
            CIlo(j) = ci(1);
            CIhi(j) = ci(2);  % Inf for a right-tailed test
        end
    end

    results = table(roiNames(:), mu(:), N, t, df, p, CIlo, CIhi, ...
        'VariableNames', {'ROI', 'MeanDifference', 'N', 't', 'df', 'p', ...
        'CI_low', 'CI_high'});
    fprintf('\nBase ROI: %s\n', plotROIs{f});
    disp(results);
end
