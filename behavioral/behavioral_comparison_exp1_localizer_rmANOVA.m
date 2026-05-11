%%% rmANOVA on behavioral data — Experiment 1 (visual category localizer)
%
% Loads per-subject performance (proportion correct) and reaction time (RT)
% saved by behavioral_performance_exp1_localizer.m and
% behavioral_reactiontime_exp2localizer.m, and runs repeated-measures ANOVAs
% with one within-subject factor: Time (t1 vs. t2).
%
% Input:  .mat files from the Exp1 behavioral extraction scripts.
% Run this script after both extraction scripts have been run for t1 and t2.

clear all;

%% USER SETTINGS
% Directory containing behavioral .mat files
baseDir = '/path/to/data/results/behavioral';

% Set to true to report RTs in milliseconds; false = seconds
convert_rt_to_ms = false;

%% Load performance and RT data
S1 = load(fullfile(baseDir, 'localizer_t1_perf.mat'));
S2 = load(fullfile(baseDir, 'localizer_t2_perf.mat'));
perf_t1 = S1.perf_results(:);
perf_t2 = S2.perf_results(:);

R1 = load(fullfile(baseDir, 'localizer_t1_rt.mat'));
R2 = load(fullfile(baseDir, 'localizer_t2_rt.mat'));
rt_t1 = R1.rt_results(:);
rt_t2 = R2.rt_results(:);

if convert_rt_to_ms
    rt_t1 = rt_t1 * 1000;
    rt_t2 = rt_t2 * 1000;
    unitLabel = 'ms';
else
    unitLabel = 's';
end

n = length(perf_t1);

%% Within-subject design: Time (t1 vs. t2)
within = table(categorical({'T1';'T2'}), 'VariableNames', {'Time'});

%% rmANOVA — performance
fprintf('\n===== rmANOVA PERFORMANCE =====\n');
fprintf('Mean T1 = %.4f, SD = %.4f\n', mean(perf_t1), std(perf_t1));
fprintf('Mean T2 = %.4f, SD = %.4f\n', mean(perf_t2), std(perf_t2));

perf_wide = table((1:n)', perf_t1, perf_t2, 'VariableNames', {'Subject','T1','T2'});
rm_perf   = fitrm(perf_wide, 'T1,T2 ~ 1', 'WithinDesign', within);
ranova_perf = ranova(rm_perf, 'WithinModel', 'Time');
disp(ranova_perf)

%% rmANOVA — reaction time
fprintf('\n===== rmANOVA REACTION TIME =====\n');
fprintf('Mean T1 = %.4f %s, SD = %.4f\n', mean(rt_t1), unitLabel, std(rt_t1));
fprintf('Mean T2 = %.4f %s, SD = %.4f\n', mean(rt_t2), unitLabel, std(rt_t2));

rt_wide = table((1:n)', rt_t1, rt_t2, 'VariableNames', {'Subject','T1','T2'});
rm_rt   = fitrm(rt_wide, 'T1,T2 ~ 1', 'WithinDesign', within);
ranova_rt = ranova(rm_rt, 'WithinModel', 'Time');
disp(ranova_rt)
