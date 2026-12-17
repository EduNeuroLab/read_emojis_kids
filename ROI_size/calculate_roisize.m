%%% ROI sizes and their correlation with reading fluency
%
% Counts the voxels of a chosen ROI in each child's native space, prints
% and saves the sizes with group mean, SD and SE, and correlates ROI size
% with reading fluency after first grade.
%
% The saved <ROI>_roisize.mat files are the input of corr_roisize_SI_lingu.m
% (Fig. S13) and corr_roisize_reading.m (Fig. S16).
%
% Labels: t1 = before, t2 = after first grade
%         reading = SLRT-II word reading (percentile)
%
% Input:  mrVista sessions with the ROI in 3DAnatomy/ROIs
%         reading scores (readingscore_final.xlsx)
% Output: <ROI>_roisize.mat (in saveDir) and <ROI>/roisize.mat (in resultsDir)
%         figure saved as .pdf, .jpg, .tif
%
% A missing ROI is stored as size 0. Mean, SD and SE include only children
% with the ROI; the correlations include all children (missing ROI = 0).
%
% Requires mrVista (initHiddenGray), parseReadingColumn.m and the
% Statistics and Machine Learning Toolbox.
% Run once per ROI — change rois in USER SETTINGS below.

clear; close all; clc;

%% USER SETTINGS
% ROI to measure (one per run)
% OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs |
%          lh_mOTS_lingu_t1 | lh_mOTS_lingu_t2 |
%          lh_mFus_faces_t1 | lh_mFus_faces | lh_pFus_faces_t1 | lh_pFus_faces
rois = {'lh_mFus_faces'};

% Use full paths below: the script changes folders while it runs.

% Directory containing the subject folders (mrVista sessions)
ExpDir = '/path/to/your/mrvista_data';

% Excel file with the reading scores
readingFile = '/path/to/your/data/readingscore_final.xlsx';

% Directory where <ROI>_roisize.mat is saved (input of the corr_roisize scripts)
saveDir = '/path/to/your/data';

% Directory where <ROI>/roisize.mat is saved
resultsDir = '/path/to/your/results/roi_size';

% Directory where the figure is saved. Do not use the output folder of
% corr_roisize_reading.m: the file names are the same and would be overwritten.
outputDir = '/path/to/your/results/figures/roi_size';

% Subject folders and matching localizer sessions
subjectSessions = {
    'sub-01_emoji/sub-01_loc_ses-04'
    'sub-02_emoji/sub-02_loc_ses-04'
    'sub-03_emoji/sub-03_loc_ses-04'
    'sub-04_emoji/FEB_25_sub-04_loc_ses-04'
    'sub-05_emoji/sub-05_loc_ses-04'
    'sub-06_emoji/sub-06_loc_ses-04'
    'sub-07_emoji/sub-07_loc_ses-04'
    'sub-08_emoji/FEB_25_sub-08_loc_ses-04'
    'sub-09_emoji/FEB_25_sub-09_loc_ses-04'
    'sub-12_emoji/sub-12_loc_ses-04'
    'sub-13_emoji/sub-13_loc_ses-04'
    'sub-14_emoji/sub-14_loc_ses-04'
    'sub-15_emoji/sub-15_loc_ses-04'
    'sub-16_emoji/FEB_25_sub-16_loc_ses-04'
    'sub-17_emoji/FEB_25_sub-17_loc_ses-04'
    'sub-18_emoji/FEB_25_sub-18_loc_ses-04'
    'sub-19_emoji/sub-19_loc_ses-04'
};

%% Calculate ROI sizes
% Rows are subjects; columns are ROIs.
% A missing ROI is stored as 0.
roisize = zeros(numel(subjectSessions), numel(rois));

for s = 1:numel(subjectSessions)
    subjectDir = fullfile(ExpDir, subjectSessions{s});

    if ~isfolder(subjectDir)
        error('Subject directory does not exist: %s', subjectDir);
    end

    cd(subjectDir);

    for r = 1:numel(rois)
        hG = initHiddenGray(4, 1, rois{r});

        if ~isempty(hG.ROIs)
            roisize(s, r) = size(hG.ROIs(1).coords, 2);
        end

        clear hG;
        close all;
    end
end

%% Save and print ROI sizes and group summary
% The summary includes only subjects with the ROI (size > 0).
hasROI = roisize(:, 1) > 0;

summary.mean = mean(roisize(hasROI, :), 1);
summary.std  = std(roisize(hasROI, :), 0, 1);
summary.n    = sum(hasROI);
summary.SE   = summary.std ./ sqrt(summary.n);

roiDir = fullfile(resultsDir, rois{1});

if ~isfolder(roiDir)
    mkdir(roiDir);
end

save(fullfile(roiDir, 'roisize.mat'), ...
    'roisize', 'subjectSessions', 'rois', 'summary');

fprintf('\nROI sizes:\n');
for s = 1:numel(subjectSessions)
    fprintf('Subject %d: %.0f\n', s, roisize(s, 1));
end
fprintf('Mean (subjects with ROI): %.2f\n', summary.mean(1));
fprintf('SD (subjects with ROI):   %.2f\n', summary.std(1));
fprintf('N (subjects with ROI):    %.0f\n', summary.n);
fprintf('SE:                       %.2f\n', summary.SE(1));

%% Load reading scores
T = readtable(readingFile, ...
    'ReadVariableNames', false, ...
    'TextType', 'string');

t1_raw = T{:, 1};  % t1 word reading
t2_raw = T{:, 3};  % t2 word reading

t1 = parseReadingColumn(t1_raw);
t2 = parseReadingColumn(t2_raw);

%% Choose the reading-score measure
y = t2(:);  % t2 word reading (use t1(:) for t1 word reading)

roiSize = roisize(:, 1);

if numel(y) ~= numel(roiSize)
    error(['There are %d reading scores but %d subjects in subjectSessions. ' ...
           'Align the spreadsheet rows to the subject list before correlating.'], ...
           numel(y), numel(roiSize));
end

%% Variables for the correlation (all subjects, missing ROI = 0)
xValid = roiSize;
yValid = y;

%% Pearson correlation and 95% confidence interval for r
[r, p] = corr(xValid, yValid, 'Type', 'Pearson');

n = numel(xValid);
alpha = 0.05;

% Fisher z confidence interval for Pearson's r
z = atanh(r);
seZ = 1 / sqrt(n - 3);
zCrit = -norminv(alpha / 2);
rCI = tanh([z - zCrit * seZ, z + zCrit * seZ]);

fprintf('\nROI size vs. reading score:\n');
fprintf('Pearson r = %.3f, 95%% CI [%.3f, %.3f], p = %.4f, N = %d\n', ...
    r, rCI(1), rCI(2), p, n);

%% Fit regression: reading fluency (x) vs. ROI size (y)
alpha = 0.05;

mdl = fitlm(yValid, xValid);

% Start the fitted line and confidence band at x = 0
xx = linspace(0, max(yValid), 200)';
[yFit, yCI] = predict(mdl, xx, 'Alpha', alpha);

%% Plot
% ROI colors: mOTS-words [78 171 69], pOTS-words [12 98 19], OTS-limbs [248 148 18],
%             mOTS-symL t1 [72 188 188], mOTS-symL t2 [0 150 160]
color = [248 148 18] / 255;

fig = figure('Color', 'w');
hold on;

% Confidence band
fill([xx; flipud(xx)], ...
     [yCI(:, 1); flipud(yCI(:, 2))], ...
     color, ...
     'FaceAlpha', 0.18, ...
     'EdgeColor', 'none');

% Regression line
plot(xx, yFit, ...
     'Color', color, ...
     'LineWidth', 2.5);

% Individual subjects: reading fluency on x, ROI size on y (grey = no ROI)
hasROI = xValid > 0;

scatter(yValid(~hasROI), xValid(~hasROI), 70, 'filled', ...
    'MarkerFaceColor', [0.3 0.3 0.3], ...
    'MarkerFaceAlpha', 0.85, ...
    'MarkerEdgeColor', 'w', ...
    'LineWidth', 0.75);

scatter(yValid(hasROI), xValid(hasROI), 70, 'filled', ...
    'MarkerFaceColor', color, ...
    'MarkerFaceAlpha', 0.85, ...
    'MarkerEdgeColor', 'w', ...
    'LineWidth', 0.75);

xlabel('Reading fluency [%tile]', 'FontSize', 14);
ylabel('ROI size [mm³]', 'FontSize', 14);

xlim([0 100]);
ylim([0 1300]);
xticks(0:20:100);
yticks(0:100:1300);

set(gca, ...
    'FontSize', 12, ...
    'LineWidth', 1.2, ...
    'TickDir', 'out', ...
    'FontName', 'Arial');

box off;
grid off;
pbaspect([1 1 1]);

%% Save figure as pdf, jpg and tif
if ~isfolder(outputDir)
    mkdir(outputDir);
end

fileBase = fullfile(outputDir, ...
    sprintf('%s_roiSize_WordReading', rois{1}));

exportgraphics(fig, [fileBase '.pdf'], 'ContentType', 'vector');
exportgraphics(fig, [fileBase '.jpg'], 'Resolution', 600);
exportgraphics(fig, [fileBase '.tif'], 'Resolution', 600);

fprintf('Figures saved to:\n%s.pdf\n%s.jpg\n%s.tif\n', ...
    fileBase, fileBase, fileBase);

%% Save ROI sizes for the corr_roisize scripts
saveFile = fullfile(saveDir, [rois{1} '_roisize.mat']);

save(saveFile, 'roisize', 'subjectSessions', 'rois', 'summary');

fprintf('ROI-size data saved to:\n%s\n', saveFile);

%% Spearman correlation of ROI size with t2 word reading
[r_s, p_s] = corr(roisize, t2, 'Type', 'Spearman')
