%%% Bar graphs of betas by match/mismatch — Experiment 2 (symbolic language / emoji task)
%
% Generates bar plots of betas (% signal change) from
% Experiment 2 for a chosen ROI, showing group mean responses to the
% language and color tasks at both timepoints (before/after first grade).
% Match and mismatch trials are shown separately within each task.
%
% Labels: L = language task, C = color task; 1 = before, 2 = after first grade
%         MA = match trials, MM = mismatch trials
%
% Input:  .mat files from extract_betas_exp2.m (one per timepoint)
% Output: figure saved as .tiff, .jpeg, .pdf
%
% Run once per ROI — change ROI in USER SETTINGS below.

%% USER SETTINGS
ROI = 'lh_OTS_limbs';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing beta .mat files from extract_betas_exp2.m
baseDir = 'path/to/your/data';

% Directory where figures will be saved
outputFolder = 'path/to/your/results/figures/exp2';

%% Load betas for both timepoints
betas_pre  = loadBetasFromMat(fullfile(baseDir, [ROI '_responded_pre_4cond_betas_emoji_t1.mat']));
betas_post = loadBetasFromMat(fullfile(baseDir, [ROI '_responded_post_4cond_betas_emoji_t2.mat']));

all_betas = [betas_pre, betas_post];

%% Select match and mismatch trials for each task x timepoint
% Conditions in all_betas (cols 1-4 = t1, cols 5-8 = t2):
%   1/5 = language match, 2/6 = language mismatch
%   3/7 = color match,    4/8 = color mismatch
data = [all_betas(:,1), all_betas(:,2), ...  % language t1: match, mismatch
        all_betas(:,3), all_betas(:,4), ...  % color t1:    match, mismatch
        all_betas(:,5), all_betas(:,6), ...  % language t2: match, mismatch
        all_betas(:,7), all_betas(:,8)];     % color t2:    match, mismatch

%% Labels and group stats
labels  = {'L1 MA' 'L1 MM' 'C1 MA' 'C1 MM' 'L2 MA' 'L2 MM' 'C1 MA' 'C1 MM'};
xvalues = mean(data, 1);
xerror  = std(data, 0, 1) ./ sqrt(size(data,1));

%% Colors
% language task = teals (light/dark), color task = browns (light/dark)
% light = t1, dark = t2; match and mismatch share the same color
cols = [72  188 188;
        72  188 188;
       220  188 160;
       220  188 160;
         0  150 160;
         0  150 160;
       145  105  63;
       145  105  63] / 255;

%% Figure
figHandle = figure('Color','w'); hold on

% Bars — uses mybar (custom lab function) if available, else built-in bar
usedMyBar = false;
if exist('mybar','file') == 2
    try
        mybar(xvalues, xerror, char(labels), [], cols, 2);
        usedMyBar = true;
    catch
    end
end

if ~usedMyBar
    b = bar(1:numel(xvalues), xvalues, 'FaceAlpha', 0.6, 'BarWidth', 0.3);
    for k = 1:numel(xvalues)
        b.CData(k,:) = cols(k,:);
    end
end

% Individual subject dots
dotSize    = 35;
darkFactor = 0.7;
alphaVal   = 0.7;

for k = 1:size(data,2)
    x = repmat(k, size(data,1), 1);
    scatter(x, data(:,k), dotSize, 'filled', ...
        'MarkerFaceColor', cols(k,:) * darkFactor, ...
        'MarkerFaceAlpha', alphaVal, ...
        'MarkerEdgeColor', 'none');
end

% Error bars
errorbar(1:numel(xvalues), xvalues, xerror, 'k', 'LineStyle', 'none', 'LineWidth', 1.5);

%% Axes styling
set(gca, 'XTick', 1:numel(labels), 'XTickLabel', labels, ...
    'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold', 'LineWidth', 2);
ylim([-0.5 1.5]);
yticks(0:0.5:1.5);
ylabel('% signal change', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
pbaspect([1 1 1]);
box off

%% Save figure as tiff, jpeg and pdf
if ~exist(outputFolder, 'dir'); mkdir(outputFolder); end

fileBase = sprintf('%s_betas_emoji', ROI);
print(figHandle, fullfile(outputFolder, [fileBase '_scatter_matchmismatch']), '-dtiff', '-r600');
print(figHandle, fullfile(outputFolder, [fileBase '_scatter_matchmismatch']), '-djpeg', '-r600');
print(figHandle, fullfile(outputFolder, [fileBase '_scatter_matchmismatch']), '-dpdf',  '-r600');

%% Helper function — loadBetasFromMat
% Searches a .mat file for the first numeric matrix and returns it.
% Used because the variable name inside the file may differ.
function betas = loadBetasFromMat(filepath)
    tmp = load(filepath);
    fn = fieldnames(tmp);
    for i = 1:numel(fn)
        v = tmp.(fn{i});
        if isstruct(v)
            fn2 = fieldnames(v);
            for j = 1:numel(fn2)
                v2 = v.(fn2{j});
                if isnumeric(v2) && ismatrix(v2) && all(size(v2) > 1)
                    betas = v2;
                    return
                end
            end
        end
        if isnumeric(v) && ismatrix(v) && all(size(v) > 1)
            betas = v;
            return
        end
    end
    error('Could not find a numeric matrix in: %s', filepath);
end