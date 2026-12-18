%%% Fig. 3E: overlap of mOTS-words and mOTS-symL — Experiment 2 (symbolic language / emoji task)
%
% Final figure panel: overlap beyond chance (delta DC = observed DC -
% chance DC) between mOTS-words and mOTS-symL before and after first grade.
% Shows group mean +/- SEM, individual subject dots and significance
% asterisks (one-tailed, one-sample t-tests against 0).
%
% Labels: mOTS-symL = language-task ROI (lh_mOTS_lingu)
%         *** p < .001, ** p < .01, * p < .05
%
% Input:  mOTS_words_overlap_Dice_results.mat from compute_dice_vs_chance.m
% Output: figure saved as .pdf, .png, .jpg

%% USER SETTINGS
% Directory containing the results of compute_dice_vs_chance.m
% (the figure is saved here as well)
outDir = 'path/to/your/results/output_DC';

baseName = 'mOTS_lingu_only_DC_chance_against_observed';
fontName = 'Arial';

%% Load results and calculate delta DC
S = load(fullfile(outDir, 'mOTS_words_overlap_Dice_results.mat'));
D = S.diceObserved - S.diceChance;

% Select mOTS-symL before / after first grade by ROI name
[found, cols] = ismember({'lh_mOTS_lingu_t1', 'lh_mOTS_lingu_t2'}, S.pairs(:, 1));
assert(all(found), 'mOTS-symL ROIs were not found in the results.');
D = D(:, cols);

% Group mean and SEM, ignoring missing ROIs
n   = sum(~isnan(D), 1);
mu  = mean(D, 1, 'omitnan');
sem = std(D, 0, 1, 'omitnan') ./ sqrt(n);

%% One-tailed, one-sample t-tests of delta DC against 0
p = nan(1, 2);
for j = 1:2
    x = D(~isnan(D(:,j)), j);
    [~, p(j), ~, st] = ttest(x, 0, 'Tail', 'right');
    fprintf('col %d: N=%d, t(%d)=%.2f, p=%.3f\n', j, numel(x), st.df, st.tstat, p(j));
end
fprintf('max subject value: %.3f / %.3f\n', max(D));

%% Colors
roiColors   = [135 187 240; 60 135 215] / 255;
stripeColor = [1 153 8] / 255;            % mOTS-words green

%% Layout (pixels)
yl   = [-0.1 0.65];
yt   = -0.1:0.1:0.6;
axW = 160; axH = 418;                    % slim panel
mL = 95; mB = 80; mT = 60; mR = 15;      % mB: room for 2-line x labels; mT: room for asterisks
spacingPx = 34;                          % distance between stripe centres
stripePx  = 16;                          % stripe thickness
fsTick = 16; fsLab = 15; fsX = 13;
starOffset = [0.025 -0.010];             % height of asterisks above the top dot, per bar

%% Figure
fig = figure('Color', 'w', 'Units', 'pixels', 'Position', [100 100 mL+axW+mR mB+axH+mT]);
ax  = axes('Units', 'pixels', 'Position', [mL mB axW axH]); hold(ax, 'on');

b = bar(ax, 1:2, mu, 0.7, 'FaceColor', 'flat', 'EdgeColor', 'none');
b.CData = roiColors;

xlim(ax, [0.4 2.6]); ylim(ax, yl);
yticks(ax, yt); yticklabels(ax, compose('%.1f', yt));   % plain minus sign, survives PowerPoint
xticks(ax, 1:2); xticklabels(ax, {'', ''});
set(ax, 'FontName', fontName, 'FontSize', fsTick, 'LineWidth', 1.2, ...
    'TickDir', 'out', 'Box', 'off', 'XColor', 'k', 'YColor', 'k');
ax.XAxis.TickLength = [0 0];
ylabel(ax, '\DeltaDC mOTS-words/mOTS-symL [AU]', 'FontSize', fsLab, 'FontWeight', 'bold');
yline(ax, 0, '-k', 'LineWidth', 1);
axis(ax, 'manual'); drawnow;

%% X labels as two-line text
% (tick labels get hidden when the panel is slim)
xLab = {{'Before', '1st grade'}, {'After', '1st grade'}};
for j = 1:2
    text(ax, j, yl(1) - 0.02, xLab{j}, 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', 'FontName', fontName, 'FontSize', fsX, ...
        'Clipping', 'off');
end

%% Stripes: 45-degree bands, clipped exactly to each bar
xl = xlim(ax);
sx = axW / diff(xl);  sy = axH / diff(yl);
toPx   = @(x, y) [(x - xl(1)) * sx, (y - yl(1)) * sy];
fromPx = @(P) [P(:,1) / sx + xl(1), P(:,2) / sy + yl(1)];
h    = stripePx / 2 * sqrt(2);
step = spacingPx * sqrt(2);
for j = 1:2
    if isnan(mu(j)) || mu(j) == 0, continue; end
    xL = j - b.BarWidth/2;  xR = j + b.BarWidth/2;
    yB = min(0, mu(j));     yT = max(0, mu(j));
    R  = [toPx(xL, yB); toPx(xR, yB); toPx(xR, yT); toPx(xL, yT)];
    barPoly = polyshape(R(:,1), R(:,2));
    X0 = min(R(:,1)); X1 = max(R(:,1));
    for c = (min(R(:,2)) - X1 - h) : step : (max(R(:,2)) - X0 + h)
        band = polyshape([X0 X1 X1 X0], [X0+c-h, X1+c-h, X1+c+h, X0+c+h]);
        clipped = intersect(barPoly, band);
        if clipped.NumRegions > 0
            V = fromPx(clipped.Vertices);
            patch(ax, V(:,1), V(:,2), stripeColor, 'EdgeColor', 'none');
        end
    end
end

%% Individual subject dots
rng(1); jitterWidth = 0.06; dotDarkening = 0.5;
for j = 1:2
    v = D(~isnan(D(:,j)), j);
    jit = (rand(numel(v), 1) - 0.5) * 2 * jitterWidth;
    dc = roiColors(j,:) * dotDarkening;
    scatter(ax, j + jit, v, 60, 'MarkerFaceColor', dc, 'MarkerEdgeColor', dc, ...
        'MarkerFaceAlpha', 0.8, 'MarkerEdgeAlpha', 0.8);
end

%% Error bars and bar outlines on top
errorbar(ax, 1:2, mu, sem, 'k', 'LineStyle', 'none', 'LineWidth', 2, 'CapSize', 8);
for j = 1:2
    if isnan(mu(j)), continue; end
    xL = j - b.BarWidth/2;  xR = j + b.BarWidth/2;
    yB = min(0, mu(j));     yT = max(0, mu(j));
    plot(ax, [xL xR xR xL xL], [yB yB yT yT yB], 'k-', 'LineWidth', 2);
end

%% Asterisks above the highest dot
for j = 1:2
    if p(j) < 0.001, s = '***'; elseif p(j) < 0.01, s = '**'; elseif p(j) < 0.05, s = '*'; else, continue; end
    text(ax, j, max(D(:,j)) + starOffset(j), s, 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom', 'FontName', fontName, 'FontSize', 28, ...
        'FontWeight', 'bold', 'Clipping', 'off');
end

%% Save figure as pdf, png and jpg
exportgraphics(fig, fullfile(outDir, [baseName '.pdf']), 'ContentType', 'vector');
exportgraphics(fig, fullfile(outDir, [baseName '.png']), 'Resolution', 600);
exportgraphics(fig, fullfile(outDir, [baseName '.jpg']), 'Resolution', 600);
