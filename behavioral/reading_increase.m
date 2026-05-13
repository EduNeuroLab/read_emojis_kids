%%% Reading score improvement — t1 to t2 (spaghetti plot + statistics)
%
% Loads SLRT-II reading scores (word or pseudoword fluency) from an Excel
% file and tests whether scores improve significantly from before (t1) to
% after (t2) first grade. Produces a bar + spaghetti plot of individual
% trajectories.
%
% SLRT-II scores are reported as percentile ranks (PR). The Excel file may
% contain non-numeric entries such as "<2", ">96", or ranges like "65-70",
% which are parsed by the helper function parseReadingColumn at the bottom.
%
% Statistics:
%   - Lilliefors test for normality of difference scores
%   - Paired t-test (t1 vs t2, one-tailed: t1 < t2)
%   - Wilcoxon signed-rank test (non-parametric alternative)
%
% Toggle between word reading (cols 1,3) and pseudoword reading (cols 2,4)
% by commenting/uncommenting the t1_raw / t2_raw lines below.
%
% Output: figure saved as .tiff, .jpeg, .pdf

%% USER SETTINGS
% Directory containing the reading score Excel file and graphics output
baseDir = '/path/to/data';

% Path to SLRT-II scores spreadsheet
xlsxFile = fullfile(baseDir, 'behavioral', 'readingscore_final.xlsx');

% Output directory for figures
outputFolder = fullfile(baseDir, 'results', 'figures', 'behavioral');

%% Load reading scores
T = readtable(xlsxFile, ...
    'ReadVariableNames', false, ...
    'TextType', 'string');

%Choose words or pseudowords
% Word reading (columns 1 and 3):
% t1_raw = T{:,1};  t2_raw = T{:,3};

% Pseudoword reading (columns 2 and 4):
t1_raw = T{:,2};   % t1 pseudoword reading score
t2_raw = T{:,4};   % t2 pseudoword reading score

% Parse non-numeric entries ("<2" → 1, ">96" → 98, "65-70" → midpoint)
t1 = parseReadingColumn(t1_raw);
t2 = parseReadingColumn(t2_raw);

%% Remove subjects with missing data at either timepoint
valid = ~isnan(t1) & ~isnan(t2);
t1v   = t1(valid);
t2v   = t2(valid);
n     = sum(valid);

%% Normality test on difference scores
diff_scores = t2v - t1v;
[h_lil, p_lil] = lillietest(diff_scores);

fprintf('\n--- Normality test (Lilliefors on t2-t1) ---\n')
fprintf('p-value:        %.4f\n', p_lil)
fprintf('Normal (a=.05): %s\n', string(~logical(h_lil)))

%% Paired t-test: t1 vs t2 (one-tailed: t1 < t2)
[h_t, p_t, ci_t, stats_t] = ttest(t1v, t2v, 'tail', 'left');

fprintf('\n--- Paired t-test: t1 vs t2 ---\n')
fprintf('t-statistic:    %.4f\n', stats_t.tstat)
fprintf('df:             %d\n',   stats_t.df)
fprintf('p (one-tailed): %.4f\n', p_t)

%% Wilcoxon signed-rank test (non-parametric)
[p, h, stats] = signrank(t1v, t2v, 'tail', 'left');
W = stats.signedrank;
r = 1 - (2 * W) / (n * (n + 1));  % effect size r

fprintf('\n--- Reading score: t1 vs t2 ---\n')
fprintf('N (valid pairs):      %d\n',   n)
fprintf('Mean t1 (SD):         %.1f (%.1f)\n', mean(t1v), std(t1v))
fprintf('Mean t2 (SD):         %.1f (%.1f)\n', mean(t2v), std(t2v))
fprintf('Median t1:            %.1f\n', median(t1v))
fprintf('Median t2:            %.1f\n', median(t2v))
fprintf('W (signed-rank sum):  %.1f\n', W)
fprintf('p (one-tailed):       %.4f\n', p)
fprintf('Significant (a=.05):  %s\n',   string(logical(h)))
fprintf('Effect size r:        %.3f\n', r)

%% Figure: bars + spaghetti lines + subject dots
data   = [t1, t2];
labels = {'t1','t2'};

% Color palette (grey tones for both timepoints)
cols = [110 120 141;
        110 120 141] / 255;

mu  = mean(data, 1);
sem = std(data, 0, 1) ./ sqrt(size(data,1));

figHandle = figure('Color','w'); hold on

% Bars (group means)
darkGrey = [0.25 0.25 0.25];
barWidth = 0.4;
b = bar(1:2, mu, 'BarWidth', barWidth, 'FaceAlpha', 0.6, ...
    'EdgeColor', darkGrey, 'LineWidth', 1.5);
b.FaceColor = 'flat';
b.CData     = cols;

% SEM error bars
errorbar(1:2, mu, sem, 'LineStyle','none', 'Color', darkGrey, ...
    'LineWidth', 1.5, 'CapSize', 6);

% Spaghetti lines (individual subject trajectories)
for i = 1:size(data,1)
    plot([1 2], [data(i,1) data(i,2)], '-', ...
        'Color', [0.8 0.8 0.8], 'LineWidth', 1.2);
end

% Individual subject dots
dotSize    = 70;
darkFactor = 0.7;
alphaVal   = 0.7;

for k = 1:size(data,2)
    xk       = repmat(k, size(data,1), 1);
    dotColor = cols(k,:) * darkFactor;
    scatter(xk, data(:,k), dotSize, 'filled', ...
        'MarkerFaceColor', dotColor, ...
        'MarkerFaceAlpha', alphaVal, ...
        'MarkerEdgeColor', 'none');
end

% Axes styling
xlim([0.5 2.5]);
ylim([0 100]);
set(gca, 'XTick', 1:2, 'XTickLabel', labels, ...
    'FontSize',16, 'FontName','Arial', 'FontWeight','normal', 'LineWidth',2);
ylabel('PR reading score', 'FontSize',16, 'FontName','Arial', 'FontWeight','bold');
pbaspect([1 2 1]);
box off

%% Save figure
if ~exist(outputFolder, 'dir'); mkdir(outputFolder); end

print(figHandle, fullfile(outputFolder, 'readingscore_scatterPW'), '-dtiff', '-r600');
print(figHandle, fullfile(outputFolder, 'readingscore_scatterPW'), '-djpeg', '-r600');
print(figHandle, fullfile(outputFolder, 'readingscore_scatterPW'), '-dpdf',  '-r600');

%% Helper function: parse reading score column
% Handles numeric values, "<X" (coded as 1), ">X" (coded as 98),
% and ranges "X-Y" (coded as midpoint).
function x = parseReadingColumn(col)
    col = string(col);
    x = nan(size(col));
    for i = 1:numel(col)
        s = strtrim(col(i));
        if s == "" || lower(s) == "nan"; continue; end
        val = str2double(s);
        if ~isnan(val); x(i) = val; continue; end
        if startsWith(s, "<"); x(i) = 1; continue; end
        if startsWith(s, ">"); x(i) = 98; continue; end
        if contains(s, "-")
            parts = split(s, "-");
            a = str2double(parts(1));
            b = str2double(parts(2));
            if ~isnan(a) && ~isnan(b); x(i) = (a + b) / 2; end
        end
    end
end
