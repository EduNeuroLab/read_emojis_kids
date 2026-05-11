%% Exp1 --- Make new loc graphics of raw betas: bars + dots ---

% Generates bar plots of raw GLM beta coefficients (% signal change) from
% Experiment 1 (visual category localizer) for a chosen ROI.
% Shows group mean responses to 5 visual categories (words, limbs, faces,
% houses, objects) at both timepoints (before/after first grade), with SEM
% error bars and individual subject dots overlaid.
%
% Input:  .mat files from extract_betas_exp1.m (one per timepoint)
% Output: figure saved as .tiff, .jpeg, .pdf
%
% Run once per ROI — change ROI name in USER SETTINGS below.

%% USER SETTINGS
ROI     = 'lh_OTS_limbs';  % change only this: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing beta .mat files from extract_betas_exp1.m
dataDir = '/path/to/data/results/betas/exp1';

% Directory where figures will be saved
outputDir = '/path/to/data/results/figures/exp1';

% Load betas for both timepoints
betas_t1 = load(fullfile(dataDir, [ROI '_loc1_betas.mat']));
betas_t2 = load(fullfile(dataDir, [ROI '_loc2_betas.mat']));
betas_t1 = betas_t1.betas_all;
betas_t2 = betas_t2.betas_all;

%% Average colored & non-colored versions per category
% Each category was shown in grayscale and colored versions (paired columns)
% Columns: 1-2=words, 3-4=limbs, 5-6=faces, 7-8=houses, 9-10=objects

% Timepoint 1 (before first grade)
words_subj_t1   = mean(betas_t1(:, [1 2]), 2);
limbs_subj_t1   = mean(betas_t1(:, [3 4]), 2);
faces_subj_t1   = mean(betas_t1(:, [5 6]), 2);
houses_subj_t1  = mean(betas_t1(:, [7 8]), 2);
objects_subj_t1 = mean(betas_t1(:, [9 10]), 2);

% Timepoint 2 (after first grade)
words_subj_t2   = mean(betas_t2(:, [1 2]), 2);
limbs_subj_t2   = mean(betas_t2(:, [3 4]), 2);
faces_subj_t2   = mean(betas_t2(:, [5 6]), 2);
houses_subj_t2  = mean(betas_t2(:, [7 8]), 2);
objects_subj_t2 = mean(betas_t2(:, [9 10]), 2);

% Assemble: columns ordered as W1,W2, L1,L2, F1,F2, H1,H2, O1,O2
% (1=before first grade, 2=after first grade)
data   = [words_subj_t1, words_subj_t2, limbs_subj_t1, limbs_subj_t2, faces_subj_t1, faces_subj_t2...
    houses_subj_t1,  houses_subj_t2, objects_subj_t1, objects_subj_t2];
labels = {'W1', 'W2', 'L1','L2', 'F1', 'F2',...
'H1', 'H2', 'O1', 'O2'};

% Group means and SEMs (across subjects)
xvalues = mean(data, 1);
xerror  = std(data, 0, 1) ./ sqrt(size(data,1));

%% Figure and colors
figHandle = figure('Color','w'); hold on

% Color palette: light/dark pairs per category
% words=greens, limbs=oranges, faces=yellows, houses=blues, objects=purples
cols = [160 202 120; 94, 179, 66;  251 188 125; 233 105 0; 246, 220, 135; 202, 155, 35;...
   155 202 233; 84 150 206; 211 169 206; 183 120 179] / 255;

%% Bars + error bars
% Uses mybar (custom lab function) if available, otherwise falls back to built-in bar
usedMyBar = false;
if exist('mybar','file') == 2
    cap = char(labels);
    try
        mybar(xvalues, xerror, cap, [], cols, 2);
        usedMyBar = true;
    catch
    end
end

if ~usedMyBar
    b = bar(1:numel(xvalues), xvalues, 'FaceAlpha', 0.6);
    for k = 1:numel(xvalues)
        b.CData(k,:) = cols(k,:);
    end
end

%% Overlay individual subject dots
dotSize    = 35;
darkFactor = 0.7;  % slightly darker than bar color
alphaVal   = 0.7;  % transparency level

for k = 1:size(data,2)
    x = repmat(k, size(data,1), 1);
    dotColor = cols(k,:) * darkFactor;
    scatter(x, data(:,k), dotSize, 'filled', ...
        'MarkerFaceColor', dotColor, ...
        'MarkerFaceAlpha', alphaVal, ...
        'MarkerEdgeColor', 'none');
end

errorbar(1:numel(xvalues), xvalues, xerror, 'k', 'LineStyle','none', 'LineWidth',1.5);

% (Optional) spaghetti lines connecting each subject across conditions
% for s = 1:size(data,1)
%     plot(1:size(data,2), data(s,:), '-', 'Color', [0 0 0 0.12], 'LineWidth', 1);
% end

%% Axes styling
set(gca, 'XTick', 1:numel(labels), 'XTickLabel', labels, ...
    'FontSize',16, 'FontName','Arial', 'FontWeight','bold', 'LineWidth',2);
ylim([-0.5 2.0]);
yticks([-0.5  0   1.0  1.5  2.0]);
ylabel('signal change [%]','FontSize',16,'FontName','Arial','FontWeight','bold');
pbaspect([1 1 2]);
box off

%% Save figure as tiff, jpeg and pdf
if ~exist(outputDir, 'dir'); mkdir(outputDir); end

fileBase = sprintf('%s_loc_betas_bars', ROI);
print(figHandle, fullfile(outputDir, fileBase), '-dtiff', '-r600');
print(figHandle, fullfile(outputDir, fileBase), '-djpeg', '-r600');
print(figHandle, fullfile(outputDir, fileBase), '-dpdf',  '-r600');
