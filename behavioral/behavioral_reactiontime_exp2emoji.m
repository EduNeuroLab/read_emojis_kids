%%% Behavioral reaction time — Experiment 2 (symbolic language / emoji task)
%
% Extracts per-subject mean reaction times (RTs) from Experiment 2 for a
% chosen timepoint, broken down by task (linguistic/color) and match
% (matching/mismatching). Structure mirrors behavioral_performance_exp2emoji.m.
%
% Condition codes in parfiles:
%   21 = linguistic match, 22 = linguistic mismatch
%   23 = color match,      24 = color mismatch
%
% Missed trials (response = 0) are excluded. RT row = row 4 of all_info
% (vs. row 3 for performance in the performance script).
% Saves per-condition summary .mat files to outDir.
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
directory = cell(length(subjects), length(sessions));
for s = 1:length(subjects)
   for se = 1:length(sessions)
       directory{s, se} = fullfile(ExpDir, subjects{s}, sessions{se}, 'Stimuli', 'parfiles');
   end
end

%% Extract RT per subject, run, and condition
% perf_results: [subjects x runs x 8 conditions] — same structure as
% behavioral_performance_exp2emoji.m but extracting row 4 (RT) instead
% of row 3 (performance)
perf_results = zeros(size(directory,1), 4, 8);
perf_rt      = zeros(size(directory,1), 4, 8);

for s = 1:length(subjects)
   for se = 1:length(sessions)
       perfFiles = dir(fullfile(directory{s, se}, '*.mat'));
       for j = 1:length(perfFiles)
           data = open(fullfile(perfFiles(j).folder, perfFiles(j).name));
           perf = data.theData.perf;

           % Extract condition codes
           condition = data.theData.type;
           condition = nonzeros(condition);
           A = num2cell(condition');
           cond_only = A(:,2:2:end);

           % Replace 0 RTs (missed trials) with 3 s (max response window)
           time = data.theData.rt;
           for k = 1:size(time,2)
               if (time(:,k)==0)
                   time(:,k) = 3.0;
               end
           end
           time = num2cell(time);

           % Build trial info matrix; remove missed trials
           response = data.theData.resp;
           all_info = [cond_only; num2cell(response); num2cell(perf); time];
           zeroIndices = find(response == 0);
           all_info(:, zeroIndices) = [];

           % Split by condition
           ind1 = cell2mat(all_info(1,:)) == 21;
           ind2 = cell2mat(all_info(1,:)) == 22;
           ind3 = cell2mat(all_info(1,:)) == 23;
           ind4 = cell2mat(all_info(1,:)) == 24;

           linguistic_trials         = cat(2, all_info(:, ind1), all_info(:, ind2));
           color_trials              = cat(2, all_info(:, ind3), all_info(:, ind4));
           match_trials              = cat(2, all_info(:, ind1), all_info(:, ind3));
           mismatch_trials           = cat(2, all_info(:, ind2), all_info(:, ind4));
           linguisticmatch_trials    = all_info(:, ind1);
           linguisticmismatch_trials = all_info(:, ind2);
           colormatch_trials         = all_info(:, ind3);
           colormismatch_trials      = all_info(:, ind4);

           % Extract mean RT (row 4 of all_info) per condition
           mean_linguistic_perf         = mean(cell2mat(linguistic_trials(4,:)));
           mean_color_perf              = mean(cell2mat(color_trials(4,:)));
           mean_match_perf              = mean(cell2mat(match_trials(4,:)));
           mean_mismatch_perf           = mean(cell2mat(mismatch_trials(4,:)));
           mean_linguisticmatch_perf    = mean(cell2mat(linguisticmatch_trials(4,:)));
           mean_linguisticmismatch_perf = mean(cell2mat(linguisticmismatch_trials(4,:)));
           mean_colormatch_perf         = mean(cell2mat(colormatch_trials(4,:)));
           mean_colormismatch_perf      = mean(cell2mat(colormismatch_trials(4,:)));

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

%% Summarize across runs
linguistic_all = perf_results(:,:,1);
color_all      = perf_results(:,:,2);
match_all      = perf_results(:,:,3);
mismatch_all   = perf_results(:,:,4);

mean_subjects_linguistic = mean(linguistic_all, 2);
mean_subjects_color      = mean(color_all, 2);
mean_subjects_match      = mean(match_all, 2);
mean_subjects_mismatch   = mean(mismatch_all, 2);

% Group stats
total_performance_linguistic = mean(mean_subjects_linguistic);
SEM_linguistic = std(mean_subjects_linguistic) / sqrt(length(mean_subjects_linguistic));
total_performance_color = mean(mean_subjects_color);
SEM_color = std(mean_subjects_color) / sqrt(length(mean_subjects_color));

% Overall RT (linguistic + color pooled)
total_performance_all = [mean_subjects_linguistic; mean_subjects_color];

%% Statistical tests
% Test difference in RT between tasks
[h_task, p_task] = ttest(mean_subjects_linguistic, mean_subjects_color);

% Test difference in RT between match and mismatch
[h_task, p_task] = ttest(mean_subjects_match, mean_subjects_mismatch);

%% Save results
if ~exist(outDir, 'dir'); mkdir(outDir); end

total_performance_save = total_performance_all(:);
mean_linguistic_save   = mean_subjects_linguistic(:);
mean_color_save        = mean_subjects_color(:);

outBase_all   = sprintf('emoji_%s_rt', timepoint);
save(fullfile(outDir, [outBase_all '.mat']), 'total_performance_save');

outBase_lingu = sprintf('emoji_%s_lingu_rt', timepoint);
save(fullfile(outDir, [outBase_lingu '.mat']), 'mean_linguistic_save');

outBase_color = sprintf('emoji_%s_color_rt', timepoint);
save(fullfile(outDir, [outBase_color '.mat']), 'mean_color_save');

fprintf('Saved RT results for timepoint %s to: %s\n', timepoint, outDir);
