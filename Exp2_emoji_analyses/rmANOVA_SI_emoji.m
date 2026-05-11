%%% rmANOVA and t-tests on Selectivity Indices (SIs) — Experiment 2 (symbolic language / emoji task)
%
% Loads per-subject SIs (language vs. color task) from calculate_SI_betas_emoji.m
% and runs a series of tests:
%   1) Overall task effect across time  — mean(SI_t1, SI_t2) vs. 0
%   2) Task effect at t1               — SI_t1 vs. 0
%   3) Task effect at t2               — SI_t2 vs. 0
%   4) Task x Time interaction         — paired t-test SI_t2 vs. SI_t1
%   5) rmANOVA for time effect         — fitrm / ranova
%
% Note: SI > 0 indicates stronger response during language task than color task.
% The paired t-test in step 4 is equivalent to the Task x Time interaction.
%
% Run once per ROI — change roiName in USER SETTINGS below.

%% USER SETTINGS
% Directory containing SI .mat files from calculate_SI_betas_emoji.m
baseDir = '/path/to/data/results/selectivity_indices/exp2';

% ROI to analyse
roiName = 'lh_OTS_limbs';  % OPTIONS: lh_mOTS_words | lh_pOTS_words | lh_OTS_limbs

%% Load SI data for both timepoints
file_t1 = fullfile(baseDir, [roiName '_SI_lingu_vs_color_emoji_t1.mat']);
file_t2 = fullfile(baseDir, [roiName '_SI_lingu_vs_color_emoji_t2.mat']);

tmp = load(file_t1);
SI_emoji_t1_lingu = tmp.lingu_vs_color_emoji_t1;

tmp = load(file_t2);
SI_emoji_t2_lingu = tmp.lingu_vs_color_emoji_t2;

% Ensure column vectors and remove any NaN pairs
x1 = SI_emoji_t1_lingu(:);
x2 = SI_emoji_t2_lingu(:);

validIdx = ~isnan(x1) & ~isnan(x2);
x1 = x1(validIdx);
x2 = x2(validIdx);
N  = numel(x1);

%% Descriptives
m1   = mean(x1);
m2   = mean(x2);
mAvg = mean((x1 + x2) / 2);

fprintf('\n========================================\n');
fprintf('ROI: %s\n', roiName);
fprintf('N = %d\n', N);
fprintf('Mean SI t1 = %.4f\n', m1);
fprintf('Mean SI t2 = %.4f\n', m2);
fprintf('Mean SI across time = %.4f\n', mAvg);
fprintf('========================================\n\n');

%% 1) Overall task effect across time — average SI vs. 0
x_avg = mean([x1 x2], 2);
[h,p,ci,stats] = ttest(x_avg, 0);
d_avg = mean(x_avg) / std(x_avg);

fprintf(['1) Overall task effect across time (average SI vs 0):\n' ...
         '   t(%d)=%.3f, p=%.4g, d=%.3f, N=%d\n' ...
         '   Mean SI across time = %.4f\n' ...
         '   95%% CI [%.4f, %.4f]\n\n'], ...
         stats.df, stats.tstat, p, d_avg, N, mean(x_avg), ci(1), ci(2));

%% 2) Task effect at t1 — SI_t1 vs. 0
[h,p,ci,stats] = ttest(x1, 0);
d_t1 = mean(x1) / std(x1);

fprintf(['2) Task effect at t1 (SI_t1 vs 0):\n' ...
         '   t(%d)=%.3f, p=%.4g, d=%.3f, N=%d\n' ...
         '   Mean SI t1 = %.4f\n' ...
         '   95%% CI [%.4f, %.4f]\n\n'], ...
         stats.df, stats.tstat, p, d_t1, N, mean(x1), ci(1), ci(2));

%% 3) Task effect at t2 — SI_t2 vs. 0
[h,p,ci,stats] = ttest(x2, 0);
d_t2 = mean(x2) / std(x2);

fprintf(['3) Task effect at t2 (SI_t2 vs 0):\n' ...
         '   t(%d)=%.3f, p=%.4g, d=%.3f, N=%d\n' ...
         '   Mean SI t2 = %.4f\n' ...
         '   95%% CI [%.4f, %.4f]\n\n'], ...
         stats.df, stats.tstat, p, d_t2, N, mean(x2), ci(1), ci(2));

%% 4) Task x Time interaction — paired t-test SI_t2 vs. SI_t1
% Tests whether the language > color preference changes from t1 to t2
[h,p,ci,stats] = ttest(x2, x1);
diffVals = x2 - x1;
dz = mean(diffVals) / std(diffVals);

fprintf(['4) Task x Time interaction (SI_t2 vs SI_t1):\n' ...
         '   t(%d)=%.3f, p=%.4g, dz=%.3f, N=%d\n' ...
         '   Mean difference (t2 - t1) = %.4f\n' ...
         '   95%% CI [%.4f, %.4f]\n\n'], ...
         stats.df, stats.tstat, p, dz, N, mean(diffVals), ci(1), ci(2));

%% 5) rmANOVA for time effect
t = table((1:N)', x1, x2, 'VariableNames', {'Subject','t1','t2'});
withinDesign = table({'t1';'t2'}, 'VariableNames', {'Time'});
rm = fitrm(t, 't1-t2 ~ 1', 'WithinDesign', withinDesign);
ranovatbl = ranova(rm);

fprintf('5) rmANOVA time effect:\n');
fprintf('   F(%d,%d) = %.3f, p = %.4f\n', ...
    ranovatbl.DF(1), ranovatbl.DF(2), ranovatbl.F(1), ranovatbl.pValue(1));
