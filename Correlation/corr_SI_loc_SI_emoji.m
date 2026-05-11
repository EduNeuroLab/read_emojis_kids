%%% Correlation: Text selectivity at t1 as predictor of linguistic SI (t2) and text SI (t2)
%
% Tests the key predictive relationship in the paper:
% Does text selectivity (SI: words > all) BEFORE first grade (loc1) predict
%   (A) linguistic selectivity (SI: language > color) AFTER first grade (emoji t2)?
%   (B) text selectivity AFTER first grade (loc2)?
%
% This is the core cross-experiment, cross-time correlation: pre-school neural
% tuning for symbolic language predicts post-school text selectivity and
% reading-related neural responses.
%
% Run once per ROI — change ROI in USER SETTINGS below.

%% USER SETTINGS
ROI = 'lh_mOTS_words';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

% Directory containing Exp 2 SI .mat files (from calculate_SI_betas_emoji.m)
dataDir_emoji = '/path/to/data/results/selectivity_indices/exp2';

% Directory containing Exp 1 SI .mat files (from compute_SI_exp1.m)
dataDir_loc = '/path/to/data/results/selectivity_indices/exp1';

% Output directory for figures
outputDir = '/path/to/data/results/figures/correlations';

% Subjects to exclude (index into the full subject list)
% sub-04 and sub-16 have no valid mOTS/pOTS ROI; for OTS-limbs use [14]
if strcmp(ROI, 'lh_OTS_limbs')
    removeIdx = [14];
else
    removeIdx = [4 16];
end

%% Load Experiment 2 SI (linguistic > color)
emojiSI_t1 = loadSingleVectorFromFile(fullfile(dataDir_emoji, [ROI '_SI_lingu_vs_color_emoji_t1.mat']));
emojiSI_t2 = loadSingleVectorFromFile(fullfile(dataDir_emoji, [ROI '_SI_lingu_vs_color_emoji_t2.mat']));

% Remove excluded subjects
emojiSI_t1(removeIdx) = [];
emojiSI_t2(removeIdx) = [];

%% Load Experiment 1 SI (words > all)
locSI_t1 = loadSingleVectorFromFile(fullfile(dataDir_loc, [ROI '_SI_words_vs_all_loc1.mat']));
locSI_t2 = loadSingleVectorFromFile(fullfile(dataDir_loc, [ROI '_SI_words_vs_all_loc2.mat']));

%% Correlations: loc SI t1 as predictor
% (A) text selectivity t1 → linguistic selectivity t2
idx_A = ~isnan(locSI_t1) & ~isnan(emojiSI_t2);
xA = locSI_t1(idx_A);  yA = emojiSI_t2(idx_A);

% (B) text selectivity t1 → text selectivity t2
idx_B = ~isnan(locSI_t1) & ~isnan(locSI_t2);
xB = locSI_t1(idx_B);  yB = locSI_t2(idx_B);

[rA, pA] = corr(xA, yA, 'Type', 'Pearson');
[rB, pB] = corr(xB, yB, 'Type', 'Pearson');

fprintf('\n===== Text selectivity t1 as predictor (%s) =====\n', ROI);
fprintf('Text SI t1 vs Lingu SI t2:  r = %.3f, p = %.4f, N = %d\n', rA, pA, numel(xA));
fprintf('Text SI t1 vs Text SI t2:   r = %.3f, p = %.4f, N = %d\n', rB, pB, numel(xB));

%% Fit models
mdlA = fitlm(xA, yA);
mdlB = fitlm(xB, yB);

%% Figure: loc SI t1 predicting both linguistic SI t2 and text SI t2
% Colors: teal = lingu SI t2, dark green = text SI t2
col_lingu = [0 150 160]  / 255;
col_text  = [94 179  66] / 255;

xmin_auto = -0.15;
xmax_auto =  0.1;
xxA = linspace(xmin_auto, xmax_auto, 200)';
xxB = linspace(xmin_auto, xmax_auto, 200)';

[yA_fit, yA_ci] = predict(mdlA, xxA, 'Alpha', 0.05);
[yB_fit, yB_ci] = predict(mdlB, xxB, 'Alpha', 0.05);

figHandle = figure('Color', 'w'); hold on

% 95% CI bands
fill([xxA; flipud(xxA)], [yA_ci(:,1); flipud(yA_ci(:,2))], col_lingu, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
fill([xxB; flipud(xxB)], [yB_ci(:,1); flipud(yB_ci(:,2))], col_text,  'FaceAlpha', 0.15, 'EdgeColor', 'none');

% Subject dots
scatter(xA, yA, 70, 'filled', 'MarkerFaceColor', col_lingu, 'MarkerFaceAlpha', 0.8);
scatter(xB, yB, 70, 'filled', 'MarkerFaceColor', col_text,  'MarkerFaceAlpha', 0.8);

% Regression lines
plot(xxA, yA_fit, 'Color', col_lingu, 'LineWidth', 2.5);
plot(xxB, yB_fit, 'Color', col_text,  'LineWidth', 2.5);

xlabel('Text SI before school (Words > All)', 'FontSize', 16, 'FontWeight', 'bold');
ylabel('Selectivity after school',            'FontSize', 16, 'FontWeight', 'bold');
xlim([xmin_auto xmax_auto]); xticks(xmin_auto:0.1:xmax_auto);
ylim([-0.1 0.3]); yticks(-0.1:0.1:0.3);
set(gca, 'FontSize', 14, 'LineWidth', 1.5, 'TickDir', 'out', 'FontName', 'Arial');
box off; pbaspect([1.2 1.4 1]);

%% Save
if ~exist(outputDir, 'dir'); mkdir(outputDir); end
fileBase = fullfile(outputDir, sprintf('%s_textSI_t1_vs_linguSI_t2_textSI_t2', ROI));
print(figHandle, fileBase, '-dtiff', '-r600');
print(figHandle, fileBase, '-djpeg', '-r600');
print(figHandle, fileBase, '-dpdf',  '-r600');
fprintf('Saved: %s\n', fileBase);

%% Helper function
function vec = loadSingleVectorFromFile(matFile)
    % Loads a .mat file and returns the first numeric vector found
    tmp = load(matFile);
    fn  = fieldnames(tmp);
    for i = 1:numel(fn)
        v = tmp.(fn{i});
        if isnumeric(v) && isvector(v) && numel(v) > 1
            vec = v(:); return
        end
    end
    error('No numeric vector found in: %s', matFile);
end
