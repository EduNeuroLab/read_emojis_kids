%%% Correlation: Word reading score (t2) vs text selectivity index (loc1, loc2, delta)
%
% Tests whether text selectivity (SI: words > all categories) in the
% localizer at t1 and/or t2 correlates with reading fluency after first
% grade (SLRT-II word reading percentile rank at t2).
%
% Also tests whether the change in SI (delta = loc2 - loc1) predicts
% reading performance. Produces two scatter plots with regression lines
% and 95% confidence bands.
%
% Standardized betas (from z-scored models) are reported alongside r and p.
%
% Toggle between word reading (cols 1,3) and pseudoword reading (cols 2,4)
% by commenting/uncommenting the read_t1/read_t2 lines below.
%
% Run once per ROI — change ROI in USER SETTINGS below.

%% USER SETTINGS
ROI = 'lh_mOTS_words';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing SI .mat files from compute_SI_exp1.m
dataDir = '/path/to/data/results/selectivity_indices/exp1';

% Path to SLRT-II reading score Excel file
xlsxFile = '/path/to/data/behavioral/readingscore_final.xlsx';

% Output directory for figures
outputFolder = '/path/to/data/results/figures/correlations';

% Subjects to exclude (index into the subject list used in compute_SI_exp1.m)
% sub-04 and sub-16 have no valid mOTS/pOTS ROI → exclude for those ROIs
% For lh_OTS_limbs, sub-04 and sub-13 have no valid ROI → use [4 13]
if strcmp(ROI, 'lh_OTS_limbs')
    removeIdx = [4 13];
else
    removeIdx = [4 16];
end

%% Load SI data
si_loc1      = loadSingleVector(fullfile(dataDir, [ROI '_SI_words_vs_all_loc1.mat']));
si_loc2      = loadSingleVector(fullfile(dataDir, [ROI '_SI_words_vs_all_loc2.mat']));
delta_loc_SI = si_loc2 - si_loc1;  % change in text selectivity over first grade

%% Load reading scores
T = readtable(xlsxFile, 'ReadVariableNames', false, 'TextType', 'string');

% Word reading (columns 1 and 3):
read_t1 = parseReadingColumn(T{:,1});  % word reading t1
read_t2 = parseReadingColumn(T{:,3});  % word reading t2

% Pseudoword reading (columns 2 and 4) — uncomment to switch:
% read_t1 = parseReadingColumn(T{:,2});
% read_t2 = parseReadingColumn(T{:,4});

% Remove excluded subjects
read_t1(removeIdx) = [];
read_t2(removeIdx) = [];

%% Correlations: reading t2 vs SI at loc1, loc2, and delta
x = read_t2;  % predictor: reading performance after first grade

% Remove NaN pairs for each comparison
idx1 = ~isnan(x) & ~isnan(si_loc1);
idx2 = ~isnan(x) & ~isnan(si_loc2);
idx3 = ~isnan(x) & ~isnan(delta_loc_SI);

x1 = x(idx1);  y1 = si_loc1(idx1);
x2 = x(idx2);  y2 = si_loc2(idx2);
x3 = x(idx3);  y3 = delta_loc_SI(idx3);

[r1,p1] = corr(x1, y1, 'Type', 'Pearson');
[r2,p2] = corr(x2, y2, 'Type', 'Pearson');
[r3,p3] = corr(x3, y3, 'Type', 'Pearson');

% Fit standardized models (for reporting betas)
mdl1z = fitlm((x1-mean(x1))/std(x1), (y1-mean(y1))/std(y1));
mdl2z = fitlm((x2-mean(x2))/std(x2), (y2-mean(y2))/std(y2));
mdl3z = fitlm((x3-mean(x3))/std(x3), (y3-mean(y3))/std(y3));

% Fit unstandardized models (for plotting)
mdl1 = fitlm(x1, y1);
mdl2 = fitlm(x2, y2);
mdl3 = fitlm(x3, y3);

ci1z = coefCI(mdl1z);
ci2z = coefCI(mdl2z);
ci3z = coefCI(mdl3z);

fprintf('\n===== Correlations: Word Reading t2 vs Text SI (%s) =====\n', ROI);
fprintf('Loc1 SI vs Reading t2:      r = %.3f, p = %.4f, N = %d | beta = %.3f [%.3f, %.3f]\n', r1, p1, numel(x1), mdl1z.Coefficients.Estimate(2), ci1z(2,1), ci1z(2,2));
fprintf('Loc2 SI vs Reading t2:      r = %.3f, p = %.4f, N = %d | beta = %.3f [%.3f, %.3f]\n', r2, p2, numel(x2), mdl2z.Coefficients.Estimate(2), ci2z(2,1), ci2z(2,2));
fprintf('Delta loc SI vs Reading t2: r = %.3f, p = %.4f, N = %d | beta = %.3f [%.3f, %.3f]\n', r3, p3, numel(x3), mdl3z.Coefficients.Estimate(2), ci3z(2,1), ci3z(2,2));

%% Figure 1: loc1 SI and loc2 SI vs reading t2
% Colors: light green = loc1, dark green = loc2
col_loc1 = [160 202 120] / 255;
col_loc2 = [ 94 179  66] / 255;

figure; hold on

xx = linspace(0, 100, 200)';
[ypred1, yci1] = predict(mdl1, xx, 'Alpha', 0.05);
[ypred2, yci2] = predict(mdl2, xx, 'Alpha', 0.05);

% 95% CI bands
fill([xx; flipud(xx)], [yci1(:,1); flipud(yci1(:,2))], col_loc1, 'FaceAlpha', 0.15, 'EdgeColor', 'none')
fill([xx; flipud(xx)], [yci2(:,1); flipud(yci2(:,2))], col_loc2, 'FaceAlpha', 0.15, 'EdgeColor', 'none')

% Regression lines
plot(xx, ypred1, 'Color', col_loc1, 'LineWidth', 2.5)
plot(xx, ypred2, 'Color', col_loc2, 'LineWidth', 2.5)

% Subject dots (circles = loc1, triangles = loc2)
plot(x1, y1, 'o', 'MarkerSize', 7, 'MarkerEdgeColor', col_loc1, 'MarkerFaceColor', 'none', 'LineWidth', 1.2, 'LineStyle', 'none')
plot(x2, y2, '^', 'MarkerSize', 7, 'MarkerEdgeColor', col_loc2, 'MarkerFaceColor', 'none', 'LineWidth', 1.2, 'LineStyle', 'none')

xlabel('Reading performance (t2)', 'FontSize', 16, 'FontWeight', 'bold')
ylabel('Selectivity Index (Words > All)', 'FontSize', 16, 'FontWeight', 'bold')
xlim([0 100]); ylim([-0.2 0.3])
set(gca, 'FontSize', 14, 'LineWidth', 1.5)
box off; set(gca, 'TickDir', 'out'); pbaspect([1.2 1 1])

if ~exist(outputFolder, 'dir'); mkdir(outputFolder); end
fileBase = sprintf('%s_corr_SI_loc_readingscore', ROI);
figHandle = gcf;
print(figHandle, fullfile(outputFolder, [fileBase '.tiff']), '-dtiff', '-r600');
print(figHandle, fullfile(outputFolder, [fileBase '.jpg']),  '-djpeg', '-r600');
print(figHandle, fullfile(outputFolder, [fileBase '.pdf']),  '-dpdf',  '-r600');

%% Figure 2: delta loc SI vs reading t2
col_delta = [50 140 50] / 255;

figure; hold on
scatter(x3, y3, 70, 'filled', 'MarkerFaceColor', col_delta + (1-col_delta)*0.1, 'MarkerFaceAlpha', 0.8)
xx3 = linspace(min([min(x3);0])-2, max(x3)+2, 200)';
plot(xx3, predict(mdl3, xx3), 'Color', col_delta, 'LineWidth', 2.5)
xlabel('Reading performance (t2)', 'FontSize', 16, 'FontWeight', 'bold')
ylabel('\Delta Loc SI (Words > All, t2 - t1)', 'FontSize', 16, 'FontWeight', 'bold')
xlim([0 100])
legend({'\Delta Loc SI'}, 'Location', 'best')
set(gca, 'FontSize', 14, 'LineWidth', 1.5)
box off; set(gca, 'TickDir', 'out'); pbaspect([1.2 1 1])

fileBase2 = sprintf('%s_corr_deltaLocSI_readingscore', ROI);
figHandle2 = gcf;
print(figHandle2, fullfile(outputFolder, [fileBase2 '.tiff']), '-dtiff', '-r600');
print(figHandle2, fullfile(outputFolder, [fileBase2 '.jpg']),  '-djpeg', '-r600');
print(figHandle2, fullfile(outputFolder, [fileBase2 '.pdf']),  '-dpdf',  '-r600');

%% Helper functions
function vec = loadSingleVector(matFile)
    tmp = load(matFile);
    fn  = fieldnames(tmp);
    for i = 1:numel(fn)
        v = tmp.(fn{i});
        if isnumeric(v) && isvector(v) && numel(v) > 1
            vec = v(:); return
        end
    end
    error('Could not find a numeric vector in: %s', matFile);
end

function x = parseReadingColumn(col)
    % Parses SLRT-II percentile rank columns which may contain entries
    % like "<2" (coded as 1), ">96" (coded as 98), or ranges "65-70"
    % (coded as midpoint). Plain numbers are returned as-is.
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
