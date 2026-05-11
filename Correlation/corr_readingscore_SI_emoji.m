%%% Correlation: Reading score (t2) vs linguistic selectivity index — Experiment 2
%
% Tests whether the linguistic SI (language > color task) from Experiment 2
% at t1 and/or t2 correlates with reading fluency after first grade
% (SLRT-II word reading percentile rank at t2).
%
% SI_t1 predicts reading ability before any formal training; SI_t2 reflects
% the neural state after first grade. Comparing the two correlation strengths
% speaks to the predictive value of pre-school symbolic language processing.
%
% Toggle between word reading (cols 1,3) and pseudoword reading (cols 2,4)
% by commenting/uncommenting the t1_raw/t2_raw lines below.
%
% Run once per ROI — change ROI in USER SETTINGS below.

%% USER SETTINGS
ROI = 'lh_mOTS_words';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing SI .mat files from calculate_SI_betas_emoji.m
baseDir = '/path/to/data/results/selectivity_indices/exp2';

% Path to SLRT-II reading score Excel file
xlsxFile = '/path/to/data/behavioral/readingscore_final.xlsx';

% Output directory for figures
outputFolder = '/path/to/data/results/figures/correlations';

%% Load SI data for Experiment 2 (both timepoints)
tmp = load(fullfile(baseDir, [ROI '_SI_lingu_vs_color_emoji_t1.mat']));
SI_emoji_t1_lingu = tmp.lingu_vs_color_emoji_t1;

tmp = load(fullfile(baseDir, [ROI '_SI_lingu_vs_color_emoji_t2.mat']));
SI_emoji_t2_lingu = tmp.lingu_vs_color_emoji_t2;

%% Load reading scores
T = readtable(xlsxFile, 'ReadVariableNames', false, 'TextType', 'string');

% Word reading (columns 1 and 3):
t1_raw = T{:,1};  % word reading t1
t2_raw = T{:,3};  % word reading t2

% Pseudoword reading (columns 2 and 4) — uncomment to switch:
% t1_raw = T{:,2};
% t2_raw = T{:,4};

t1 = parseReadingColumn(t1_raw);
t2 = parseReadingColumn(t2_raw);

%% Correlations: reading t2 vs linguistic SI at t1 and t2
% Colors: light teal = SI t1, dark teal = SI t2
col_t1 = [72 188 188] / 255;
col_t2 = [0 150 160]  / 255;

x  = t2;  % predictor: reading after first grade
y1 = SI_emoji_t1_lingu;
y2 = SI_emoji_t2_lingu;

% Remove NaN pairs for each comparison
idx1 = ~isnan(x) & ~isnan(y1);
idx2 = ~isnan(x) & ~isnan(y2);

x1 = x(idx1);  y1 = y1(idx1);
x2 = x(idx2);  y2 = y2(idx2);

[r1,p1] = corr(x1, y1, 'Type', 'Pearson');
[r2,p2] = corr(x2, y2, 'Type', 'Pearson');

% Fit standardized models (for betas)
mdl1z = fitlm((x1-mean(x1))/std(x1), (y1-mean(y1))/std(y1));
mdl2z = fitlm((x2-mean(x2))/std(x2), (y2-mean(y2))/std(y2));

% Fit unstandardized models (for plotting)
mdl1 = fitlm(x1, y1);
mdl2 = fitlm(x2, y2);

ci1z = coefCI(mdl1z);
ci2z = coefCI(mdl2z);

fprintf('\n===== Correlations: Reading t2 vs Linguistic SI (%s) =====\n', ROI);
fprintf('Lingu SI t1 vs Reading t2: r = %.3f, p = %.4f, N = %d | beta = %.3f [%.3f, %.3f]\n', r1, p1, numel(x1), mdl1z.Coefficients.Estimate(2), ci1z(2,1), ci1z(2,2));
fprintf('Lingu SI t2 vs Reading t2: r = %.3f, p = %.4f, N = %d | beta = %.3f [%.3f, %.3f]\n', r2, p2, numel(x2), mdl2z.Coefficients.Estimate(2), ci2z(2,1), ci2z(2,2));

%% Figure: SI t1 and SI t2 vs reading t2
figure; hold on

xx = linspace(0, max(x)*1.05, 200)';
[ypred1, yci1] = predict(mdl1, xx, 'Alpha', 0.05);
[ypred2, yci2] = predict(mdl2, xx, 'Alpha', 0.05);

% 95% CI bands
fill([xx; flipud(xx)], [yci1(:,1); flipud(yci1(:,2))], col_t1, 'FaceAlpha', 0.15, 'EdgeColor', 'none')
fill([xx; flipud(xx)], [yci2(:,1); flipud(yci2(:,2))], col_t2, 'FaceAlpha', 0.15, 'EdgeColor', 'none')

% Regression lines
plot(xx, ypred1, 'Color', col_t1, 'LineWidth', 2.5)
plot(xx, ypred2, 'Color', col_t2, 'LineWidth', 2.5)

% Subject dots (circles = t1, triangles = t2)
plot(x1, y1, 'o', 'MarkerSize', 7, 'MarkerEdgeColor', col_t1, 'MarkerFaceColor', 'none', 'LineWidth', 1.2, 'LineStyle', 'none')
plot(x2, y2, '^', 'MarkerSize', 7, 'MarkerEdgeColor', col_t2, 'MarkerFaceColor', 'none', 'LineWidth', 1.2, 'LineStyle', 'none')

xlabel('Reading performance (t2)', 'FontSize', 16, 'FontWeight', 'bold')
ylabel('Selectivity Index (Linguistic > Color)', 'FontSize', 16, 'FontWeight', 'bold')
xlim([0 100]); ylim([-0.2 0.3])
set(gca, 'FontSize', 14, 'LineWidth', 1.5)
box off; set(gca, 'TickDir', 'out'); pbaspect([1.2 1 1])

%% Save
if ~exist(outputFolder, 'dir'); mkdir(outputFolder); end
fileBase = sprintf('%s_corr_SI_emoji_readingscore', ROI);
figHandle = gcf;
print(figHandle, fullfile(outputFolder, [fileBase '_scatter.tiff']), '-dtiff', '-r600');
print(figHandle, fullfile(outputFolder, [fileBase '_scatter.jpg']),  '-djpeg', '-r600');
print(figHandle, fullfile(outputFolder, [fileBase '_scatter.pdf']),  '-dpdf',  '-r600');

%% Helper function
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
            a = str2double(parts(1)); b = str2double(parts(2));
            if ~isnan(a) && ~isnan(b); x(i) = (a+b)/2; end
        end
    end
end
