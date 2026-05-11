%%% rmANOVA on behavioral data — Experiment 2 (symbolic language / emoji task)
%
% Loads per-subject performance (proportion correct) and reaction time (RT)
% saved by behavioral_performance_exp2emoji.m and behavioral_reactiontime_exp2emoji.m,
% and runs repeated-measures ANOVAs with within-subject factors:
%   Task : linguistic vs. color
%   Time : t1 (before first grade) vs. t2 (after first grade)
%
% Also runs separate ANOVAs per timepoint (task effect only) and prints
% full summary statistics to the console.
%
% Input:  .mat files from behavioral_performance_exp2emoji.m and
%         behavioral_reactiontime_exp2emoji.m
% Run this script after both behavioral extraction scripts have been run
% for t1 and t2.

clear all;

%% USER SETTINGS
% Directory containing behavioral .mat files
baseDir = '/path/to/data/results/behavioral';

%% Load performance and RT data for both timepoints and tasks
perf_lingu_t1 = load(fullfile(baseDir, 'emoji_t1_lingu_perf.mat'));
perf_lingu_t1 = perf_lingu_t1.mean_linguistic_save;
perf_lingu_t2 = load(fullfile(baseDir, 'emoji_t2_lingu_perf.mat'));
perf_lingu_t2 = perf_lingu_t2.mean_linguistic_save;
perf_color_t1 = load(fullfile(baseDir, 'emoji_t1_color_perf.mat'));
perf_color_t1 = perf_color_t1.mean_color_save;
perf_color_t2 = load(fullfile(baseDir, 'emoji_t2_color_perf.mat'));
perf_color_t2 = perf_color_t2.mean_color_save;

rt_lingu_t1 = load(fullfile(baseDir, 'emoji_t1_lingu_rt.mat'));
rt_lingu_t1 = rt_lingu_t1.mean_linguistic_save;
rt_lingu_t2 = load(fullfile(baseDir, 'emoji_t2_lingu_rt.mat'));
rt_lingu_t2 = rt_lingu_t2.mean_linguistic_save;
rt_color_t1 = load(fullfile(baseDir, 'emoji_t1_color_rt.mat'));
rt_color_t1 = rt_color_t1.mean_color_save;
rt_color_t2 = load(fullfile(baseDir, 'emoji_t2_color_rt.mat'));
rt_color_t2 = rt_color_t2.mean_color_save;

n = length(perf_lingu_t1);

%% Within-subject design: Task x Time
within = table(categorical({'lingu';'lingu';'color';'color'}), ...
               categorical({'T1';'T2';'T1';'T2'}), ...
               'VariableNames', {'Task','Time'});

%% rmANOVA — performance: Task x Time
fprintf('\n===== rmANOVA PERFORMANCE =====\n');
perf_wide = table((1:n)', perf_lingu_t1, perf_lingu_t2, perf_color_t1, perf_color_t2, ...
    'VariableNames', {'Subject','lingu_T1','lingu_T2','color_T1','color_T2'});
rm_perf = fitrm(perf_wide, 'lingu_T1,lingu_T2,color_T1,color_T2 ~ 1', 'WithinDesign', within);
ranova_perf = ranova(rm_perf, 'WithinModel', 'Task*Time');
disp(ranova_perf)

%% rmANOVA — RT: Task x Time
fprintf('\n===== rmANOVA REACTION TIME =====\n');
rt_wide = table((1:n)', rt_lingu_t1, rt_lingu_t2, rt_color_t1, rt_color_t2, ...
    'VariableNames', {'Subject','lingu_T1','lingu_T2','color_T1','color_T2'});
rm_rt = fitrm(rt_wide, 'lingu_T1,lingu_T2,color_T1,color_T2 ~ 1', 'WithinDesign', within);
ranova_rt = ranova(rm_rt, 'WithinModel', 'Task*Time');
disp(ranova_rt)

%% Summary statistics
fprintf('\n===== SUMMARY STATISTICS =====\n');

fprintf('\n--- Performance (mean %% correct +/- SE) ---\n');
fprintf('Linguistic T1: %.0f%% +/- %.0f%%\n', mean(perf_lingu_t1)*100, (std(perf_lingu_t1)/sqrt(n))*100);
fprintf('Linguistic T2: %.0f%% +/- %.0f%%\n', mean(perf_lingu_t2)*100, (std(perf_lingu_t2)/sqrt(n))*100);
fprintf('Color T1:      %.0f%% +/- %.0f%%\n', mean(perf_color_t1)*100, (std(perf_color_t1)/sqrt(n))*100);
fprintf('Color T2:      %.0f%% +/- %.0f%%\n', mean(perf_color_t2)*100, (std(perf_color_t2)/sqrt(n))*100);

% Convert RTs to milliseconds for reporting
rt_lingu_t1_ms = rt_wide.lingu_T1 * 1000;
rt_lingu_t2_ms = rt_wide.lingu_T2 * 1000;
rt_color_t1_ms = rt_wide.color_T1 * 1000;
rt_color_t2_ms = rt_wide.color_T2 * 1000;

fprintf('\n--- Reaction Times (mean +/- SE in ms) ---\n');
fprintf('Linguistic T1: %.0f ms +/- %.0f ms\n', mean(rt_lingu_t1_ms), std(rt_lingu_t1_ms)/sqrt(n));
fprintf('Linguistic T2: %.0f ms +/- %.0f ms\n', mean(rt_lingu_t2_ms), std(rt_lingu_t2_ms)/sqrt(n));
fprintf('Color T1:      %.0f ms +/- %.0f ms\n', mean(rt_color_t1_ms), std(rt_color_t1_ms)/sqrt(n));
fprintf('Color T2:      %.0f ms +/- %.0f ms\n', mean(rt_color_t2_ms), std(rt_color_t2_ms)/sqrt(n));

%% rmANOVA — performance: task effect at each timepoint separately
within_1factor = table(categorical({'lingu';'color'}), 'VariableNames', {'Task'});

fprintf('\n===== rmANOVA PERFORMANCE - T1 only =====\n');
perf_wide_t1 = table((1:n)', perf_lingu_t1, perf_color_t1, 'VariableNames', {'Subject','lingu','color'});
rm_perf_t1 = fitrm(perf_wide_t1, 'lingu,color ~ 1', 'WithinDesign', within_1factor);
disp(ranova(rm_perf_t1, 'WithinModel', 'Task'))

fprintf('\n===== rmANOVA PERFORMANCE - T2 only =====\n');
perf_wide_t2 = table((1:n)', perf_lingu_t2, perf_color_t2, 'VariableNames', {'Subject','lingu','color'});
rm_perf_t2 = fitrm(perf_wide_t2, 'lingu,color ~ 1', 'WithinDesign', within_1factor);
disp(ranova(rm_perf_t2, 'WithinModel', 'Task'))

%% rmANOVA — RT: task effect at each timepoint separately
fprintf('\n===== rmANOVA REACTION TIME - T1 only =====\n');
rt_wide_t1 = table((1:n)', rt_lingu_t1, rt_color_t1, 'VariableNames', {'Subject','lingu','color'});
rm_rt_t1 = fitrm(rt_wide_t1, 'lingu,color ~ 1', 'WithinDesign', within_1factor);
disp(ranova(rm_rt_t1, 'WithinModel', 'Task'))

fprintf('\n===== rmANOVA REACTION TIME - T2 only =====\n');
rt_wide_t2 = table((1:n)', rt_lingu_t2, rt_color_t2, 'VariableNames', {'Subject','lingu','color'});
rm_rt_t2 = fitrm(rt_wide_t2, 'lingu,color ~ 1', 'WithinDesign', within_1factor);
disp(ranova(rm_rt_t2, 'WithinModel', 'Task'))
