%%% Correlation: Emoji linguistic SI (t1) predicts text selectivity change and vice versa
%
% Tests two related questions:
%
% Figure 1 — Does change in text selectivity (delta loc SI = loc2 - loc1)
%   correlate with linguistic SI from Experiment 2 at t1 and t2?
%   i.e., do children who develop more text selectivity also show stronger
%   symbolic language processing?
%
% Figure 2 — Does linguistic SI before school (emoji t1) predict:
%   (A) linguistic SI after school (emoji t2)?
%   (B) text selectivity after school (loc SI t2)?
%   This tests whether pre-school symbolic language processing predicts
%   later text-selective neural responses.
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

% Developmental change in text selectivity over first grade
deltaLocSI = locSI_t2 - locSI_t1;

%% Correlations for Figure 1: delta loc SI vs emoji SI t1 and t2
idx1 = ~isnan(deltaLocSI) & ~isnan(emojiSI_t1);
idx2 = ~isnan(deltaLocSI) & ~isnan(emojiSI_t2);
x1 = deltaLocSI(idx1);  y1 = emojiSI_t1(idx1);
x2 = deltaLocSI(idx2);  y2 = emojiSI_t2(idx2);

[r1,p1] = corr(x1, y1, 'Type', 'Pearson');
[r2,p2] = corr(x2, y2, 'Type', 'Pearson');

% Additional correlations reported in console
idx_emoji = ~isnan(emojiSI_t1) & ~isnan(emojiSI_t2);
emoji_t1_full = emojiSI_t1(idx_emoji);
emoji_t2_full = emojiSI_t2(idx_emoji);
[r3,p3] = corr(emoji_t1_full, emoji_t2_full, 'Type', 'Pearson');  % emoji SI stability t1→t2
[r4,p4] = corr(y1, locSI_t2,  'Type', 'Pearson');                  % emoji SI t1 vs loc SI t2

fprintf('\n===== Delta Localizer SI (t2-t1) vs Emoji SI (%s) =====\n', ROI);
fprintf('Emoji SI t1 vs \x0394LocSI:       r = %.3f, p = %.4f, N = %d\n', r1, p1, numel(x1));
fprintf('Emoji SI t2 vs \x0394LocSI:       r = %.3f, p = %.4f, N = %d\n', r2, p2, numel(x2));
fprintf('Emoji SI t1 vs Loc SI t2:     r = %.3f, p = %.4f, N = %d\n', r4, p4, numel(y1));
fprintf('Emoji SI t1 vs Emoji SI t2:   r = %.3f, p = %.4f, N = %d\n', r3, p3, numel(emoji_t1_full));

%% Figure 1: delta loc SI vs emoji SI t1 and t2
mdl1 = fitlm(x1, y1);
mdl2 = fitlm(x2, y2);

col_t1    = [72  188 188] / 255;  % light teal = emoji SI t1
col_t2    = [0   150 160] / 255;  % dark teal  = emoji SI t2

xmin = min([min(x1); min(x2); 0]) - 0.05;
xmax = max([max(x1); max(x2); 0]) + 0.05;
xx   = linspace(xmin, xmax, 200)';
[yfit1, yci1] = predict(mdl1, xx, 'Alpha', 0.05);
[yfit2, yci2] = predict(mdl2, xx, 'Alpha', 0.05);

figHandle = figure('Color','w'); hold on

fill([xx; flipud(xx)], [yci1(:,1); flipud(yci1(:,2))], col_t1, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
fill([xx; flipud(xx)], [yci2(:,1); flipud(yci2(:,2))], col_t2, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
scatter(x1, y1, 70, 'filled', 'MarkerFaceColor', col_t1 + (1-col_t1)*0.1, 'MarkerFaceAlpha', 0.8);
scatter(x2, y2, 70, 'filled', 'MarkerFaceColor', col_t2 + (1-col_t2)*0.1, 'MarkerFaceAlpha', 0.8);
plot(xx, yfit1, 'Color', col_t1, 'LineWidth', 2.5);
plot(xx, yfit2, 'Color', col_t2, 'LineWidth', 2.5);

xlabel('\Delta Localizer SI (Words > All): t2 - t1', 'FontSize', 16, 'FontWeight', 'bold');
ylabel('Emoji SI (Linguistic > Color)',              'FontSize', 16, 'FontWeight', 'bold');
legend({'Emoji SI t1', 'Emoji SI t2'}, 'Location', 'best');
set(gca, 'FontSize', 14, 'LineWidth', 1.5, 'TickDir', 'out', 'FontName', 'Arial');
box off; pbaspect([1.2 1 1]);

if ~exist(outputDir, 'dir'); mkdir(outputDir); end
fileBase = fullfile(outputDir, sprintf('%s_deltaLocSI_vs_emojiSI', ROI));
print(figHandle, fileBase, '-dtiff', '-r600');
print(figHandle, fileBase, '-djpeg', '-r600');
print(figHandle, fileBase, '-dpdf',  '-r600');
fprintf('Saved: %s\n', fileBase);

%% Figure 2: emoji SI t1 predicting emoji SI t2 and loc SI t2
% Tests whether pre-school symbolic language processing predicts both later
% symbolic language processing and text selectivity after first grade
mdl3 = fitlm(emoji_t1_full, emoji_t2_full);  % lingu SI t1 → lingu SI t2
mdl4 = fitlm(y1, locSI_t2);                  % lingu SI t1 → text SI t2

col_lingu = [0   150 160] / 255;  % teal  = lingu SI t1 → lingu SI t2
col_text  = [94  179  66] / 255;  % green = lingu SI t1 → text SI t2

x_all = [emoji_t1_full; y1(~isnan(y1))];
xmin2 = min([-0.2; x_all]) - 0.02;
xmax2 = max(x_all) + 0.02;
xx3 = linspace(xmin2, xmax2, 200)';
xx4 = linspace(xmin2, xmax2, 200)';

[yfit3, yci3] = predict(mdl3, xx3, 'Alpha', 0.05);
[yfit4, yci4] = predict(mdl4, xx4, 'Alpha', 0.05);

figHandle2 = figure('Color','w'); hold on

fill([xx3; flipud(xx3)], [yci3(:,1); flipud(yci3(:,2))], col_lingu, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
fill([xx4; flipud(xx4)], [yci4(:,1); flipud(yci4(:,2))], col_text,  'FaceAlpha', 0.15, 'EdgeColor', 'none');
scatter(emoji_t1_full, emoji_t2_full, 70, 'filled', 'MarkerFaceColor', col_lingu + (1-col_lingu)*0.1, 'MarkerFaceAlpha', 0.8);
scatter(y1, locSI_t2, 70, 'filled', 'MarkerFaceColor', col_text + (1-col_text)*0.1, 'MarkerFaceAlpha', 0.8);
plot(xx3, yfit3, 'Color', col_lingu, 'LineWidth', 2.5);
plot(xx4, yfit4, 'Color', col_text,  'LineWidth', 2.5);

xlabel('Linguistic selectivity before school', 'FontSize', 16, 'FontWeight', 'bold');
ylabel('Lingu & Text SI after school',         'FontSize', 16, 'FontWeight', 'bold');
xlim([xmin2, xmax2]); xticks([-0.2 -0.1 0 0.1 0.2]);
set(gca, 'FontSize', 14, 'LineWidth', 1.5, 'TickDir', 'out', 'FontName', 'Arial');
box off; pbaspect([1.2 1.4 1]);

fileBase2 = fullfile(outputDir, sprintf('%s_linguSI_t1_linguSI_t2_locSI_t2', ROI));
print(figHandle2, fileBase2, '-dtiff', '-r600');
print(figHandle2, fileBase2, '-djpeg', '-r600');
print(figHandle2, fileBase2, '-dpdf',  '-r600');
fprintf('Saved: %s\n', fileBase2);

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
