%%% Behavioral performance — Experiment 2 (symbolic language / emoji task)
%
% Extracts per-subject mean performance (proportion correct) from
% Experiment 2 for a chosen timepoint, broken down by:
%   - task:  linguistic vs. color
%   - match: matching vs. mismatching pairs
%   - task x match: linguistic match/mismatch, color match/mismatch
%
% Condition codes in parfiles:
%   21 = linguistic match, 22 = linguistic mismatch
%   23 = color match,      24 = color mismatch
%
% Missed trials (no button press, response = 0) are excluded before
% computing means. Saves per-condition summary .mat files to outDir.
%
% Run once per timepoint — set timepoint in USER SETTINGS below.

%% USER SETTINGS
timepoint = 't1';  % OPTIONS: 't1' (before first grade) | 't2' (after first grade)

% Root directory of subject fMRI data
ExpDir = '/path/to/data';

% Output directory for saved .mat files
outDir = '/path/to/data/results/behavioral';

%% Subject and session lists
% ses-01 = before first grade (t1), ses-03 = after first grade (t2)
subjects = {'sub-01_emoji','sub-02_emoji','sub-03_emoji','sub-04_emoji','sub-05_emoji', ...
            'sub-06_emoji','sub-07_emoji','sub-08_emoji','sub-09_emoji', ...
            'sub-12_emoji','sub-13_emoji','sub-14_emoji','sub-15_emoji','sub-16_emoji', ...
            'sub-17_emoji','sub-18_emoji','sub-19_emoji'};

if strcmp(timepoint, 't1')
    sessions = {'sub-01_emoji_ses-01','sub-02_emoji_ses-01','sub-03_emoji_ses-01','sub-04_emoji_ses-01','sub-05_emoji_ses-01', ...
                'sub-06_emoji_ses-01','sub-07_emoji_ses-01','sub-08_emoji_ses-01','sub-09_emoji_ses-01', ...
                'sub-12_emoji_ses-01','sub-13_emoji_ses-01','sub-14_emoji_ses-01','sub-15_emoji_ses-01','sub-16_emoji_ses-01', ...
                'sub-17_emoji_ses-01','sub-18_emoji_ses-01','sub-19_emoji_ses-01'};
else
    sessions = {'sub-01_emoji_ses-03','sub-02_emoji_ses-03','sub-03_emoji_ses-03','sub-04_emoji_ses-03','sub-05_emoji_ses-03', ...
                'sub-06_emoji_ses-03','sub-07_emoji_ses-03','sub-08_emoji_ses-03','sub-09_emoji_ses-03', ...
                'sub-12_emoji_ses-03','sub-13_emoji_ses-03','sub-14_emoji_ses-03','sub-15_emoji_ses-03','sub-16_emoji_ses-03', ...
                'sub-17_emoji_ses-03','sub-18_emoji_ses-03','sub-19_emoji_ses-03'};
end

%% Build paths to parfile directories
% Parfiles (.mat) store trial-by-trial condition codes, responses, and RTs
ExpDir = fullfile(ExpDir);
directory = cell(length(subjects), length(sessions));
for s = 1:length(subjects)
   for se = 1:length(sessions)
       directory{s, se} = fullfile(ExpDir, subjects{s}, sessions{se}, 'Stimuli', 'parfiles');
   end
end

%% Extract performance per subject, run, and condition
% perf_results: [subjects x runs x 8 conditions]
%   dim 3: 1=linguistic, 2=color, 3=match, 4=mismatch,
%          5=lingu-match, 6=lingu-mismatch, 7=color-match, 8=color-mismatch
perf_results = zeros(size(directory,1), 4, 8);
perf_rt      = zeros(size(directory,1), 4, 8);

for s = 1:length(subjects)
   for se = 1:length(sessions)
       perfFiles = dir(fullfile(directory{s, se}, '*.mat'));
       for j = 1:length(perfFiles)
           data = open(fullfile(perfFiles(j).folder, perfFiles(j).name));
           perf = data.theData.perf;

           % Extract condition codes (every 2nd element = condition number)
           condition = data.theData.type;
           condition = nonzeros(condition);
           A = num2cell(condition');
           cond_only = A(:,2:2:end);  % conditions for each of the 16 trials

           % Get reaction times; replace 0 (no response) with 3 s (max RT)
           time = data.theData.rt;
           for k = 1:size(time,2)
               if (time(:,k)==0)
                   time(:,k) = 3.0;
               end
           end
           time = num2cell(time);

           % Concatenate condition, response, performance, and RT per trial
           response = data.theData.resp;  % 1=responded, 0=missed
           all_info = [cond_only; num2cell(response); num2cell(perf); time];

           % Remove missed trials (no button press)
           zeroIndices = find(response == 0);
           all_info(:, zeroIndices) = [];

           % Split trials by condition code
           ind1 = cell2mat(all_info(1,:)) == 21;  % linguistic match
           ind2 = cell2mat(all_info(1,:)) == 22;  % linguistic mismatch
           ind3 = cell2mat(all_info(1,:)) == 23;  % color match
           ind4 = cell2mat(all_info(1,:)) == 24;  % color mismatch

           linguistic_trials     = cat(2, all_info(:, ind1), all_info(:, ind2));
           color_trials          = cat(2, all_info(:, ind3), all_info(:, ind4));
           match_trials          = cat(2, all_info(:, ind1), all_info(:, ind3));
           mismatch_trials       = cat(2, all_info(:, ind2), all_info(:, ind4));
           linguisticmatch_trials    = all_info(:, ind1);
           linguisticmismatch_trials = all_info(:, ind2);
           colormatch_trials         = all_info(:, ind3);
           colormismatch_trials      = all_info(:, ind4);

           % Compute mean performance (row 3 = perf) per condition
           mean_linguistic_perf      = mean(cell2mat(linguistic_trials(3,:)));
           mean_color_perf           = mean(cell2mat(color_trials(3,:)));
           mean_match_perf           = mean(cell2mat(match_trials(3,:)));
           mean_mismatch_perf        = mean(cell2mat(mismatch_trials(3,:)));
           mean_linguisticmatch_perf = mean(cell2mat(linguisticmatch_trials(3,:)));
           mean_linguisticmismatch_perf = mean(cell2mat(linguisticmismatch_trials(3,:)));
           mean_colormatch_perf      = mean(cell2mat(colormatch_trials(3,:)));
           mean_colormismatch_perf   = mean(cell2mat(colormismatch_trials(3,:)));

           perf_results(s, j, 1) = mean_linguistic_perf;
           perf_results(s, j, 2) = mean_color_perf;
           perf_results(s, j, 3) = mean_match_perf;
           perf_results(s, j, 4) = mean_mismatch_perf;
           perf_results(s, j, 5) = mean_linguisticmatch_perf;
           perf_results(s, j, 6) = mean_linguisticmismatch_perf;
           perf_results(s, j, 7) = mean_colormatch_perf;
           perf_results(s, j, 8) = mean_colormismatch_perf;
       end
   end
end

%% Summarize across runs and compute group stats
linguistic_all   = perf_results(:,:,1);
color_all        = perf_results(:,:,2);
match_all        = perf_results(:,:,3);
mismatch_all     = perf_results(:,:,4);

% Per-subject mean (averaged across runs)
mean_subjects_linguistic = mean(linguistic_all, 2);
mean_subjects_color      = mean(color_all, 2);
mean_subjects_match      = mean(match_all, 2);
mean_subjects_mismatch   = mean(mismatch_all, 2);

% Group stats
total_performance_linguistic = mean(mean_subjects_linguistic);
SEM_linguistic = std(mean_subjects_linguistic) / sqrt(length(mean_subjects_linguistic));
total_performance_color = mean(mean_subjects_color);
SEM_color = std(mean_subjects_color) / sqrt(length(mean_subjects_color));
total_performance_match = mean(mean_subjects_match);
SEM_match = std(mean_subjects_match) / sqrt(length(mean_subjects_match));
total_performance_mismatch = mean(mean_subjects_mismatch);
SEM_mismatch = std(mean_subjects_mismatch) / sqrt(length(mean_subjects_mismatch));

% Overall performance (linguistic + color pooled)
total_performance_all = [mean_subjects_linguistic; mean_subjects_color];
total_performance_overall = mean(total_performance_all);
SEM_overall = std(total_performance_all) / sqrt(length(total_performance_all));

%% Statistical tests
% Test overall performance against chance (0.5 = chance for 2AFC task)
[h_task, p_task] = ttest(total_performance_all, 0.5);

% Test difference between tasks
[h_task, p_task] = ttest(mean_subjects_linguistic, mean_subjects_color);

% Test difference between match and mismatch trials
[h_task, p_task] = ttest(mean_subjects_match, mean_subjects_mismatch);

%% Save results
if ~exist(outDir, 'dir'); mkdir(outDir); end

total_performance_save = total_performance_all(:);
mean_linguistic_save   = mean_subjects_linguistic(:);
mean_color_save        = mean_subjects_color(:);

outBase_all   = sprintf('emoji_%s_perf', timepoint);
save(fullfile(outDir, [outBase_all '.mat']), 'total_performance_save');

outBase_lingu = sprintf('emoji_%s_lingu_perf', timepoint);
save(fullfile(outDir, [outBase_lingu '.mat']), 'mean_linguistic_save');

outBase_color = sprintf('emoji_%s_color_perf', timepoint);
save(fullfile(outDir, [outBase_color '.mat']), 'mean_color_save');

fprintf('Saved performance results for timepoint %s to: %s\n', timepoint, outDir);
