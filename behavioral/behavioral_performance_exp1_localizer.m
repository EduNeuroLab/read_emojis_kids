%%% Behavioral performance — Experiment 1 (visual category localizer)
%
% Extracts per-subject mean hit rate (proportion correct) from the oddball
% detection task in Experiment 1 across all runs, for a chosen timepoint.
% Saves one .mat file per timepoint to outDir.
%
% Condition codes in parfiles: any non-zero = target (oddball) present.
% propHit = proportion of targets correctly detected per run.
%
% Run once per timepoint — set timepoint in USER SETTINGS below.

%% USER SETTINGS
timepoint = 't1';  % OPTIONS: 't1' (before first grade) | 't2' (after first grade)

% Root directory of subject fMRI data
ExpDir = '/path/to/data';

% Output directory for saved .mat files
outDir = '/path/to/data/results/behavioral';

%% Subject and session lists
% ses-02 = before first grade (t1), ses-04 = after first grade (t2)
% FEB_25_ prefix = subjects scanned in February 2025 (later scan date)
subjects = {'sub-01_emoji','sub-02_emoji','sub-03_emoji','sub-04_emoji','sub-05_emoji', ...
            'sub-06_emoji','sub-07_emoji','sub-08_emoji','sub-09_emoji', ...
            'sub-12_emoji','sub-13_emoji','sub-14_emoji','sub-15_emoji','sub-16_emoji', ...
            'sub-17_emoji','sub-18_emoji','sub-19_emoji'};

if strcmp(timepoint, 't1')
    sessions = {'sub-01_loc_ses-02','sub-02_loc_ses-02','sub-03_loc_ses-02','sub-04_loc_ses-02','sub-05_loc_ses-02', ...
                'sub-06_loc_ses-02','sub-07_loc_ses-02','sub-08_loc_ses-02','sub-09_loc_ses-02', ...
                'sub-12_loc_ses-02','sub-13_loc_ses-02','sub-14_loc_ses-02','sub-15_loc_ses-02','sub-16_loc_ses-02', ...
                'sub-17_loc_ses-02','sub-18_loc_ses-02','sub-19_loc_ses-02'};
else
    sessions = {'sub-01_loc_ses-04','sub-02_loc_ses-04','sub-03_loc_ses-04','FEB_25_sub-04_loc_ses-04','sub-05_loc_ses-04', ...
                'sub-06_loc_ses-04','sub-07_loc_ses-04','FEB_25_sub-08_loc_ses-04','FEB_25_sub-09_loc_ses-04', ...
                'sub-12_loc_ses-04','sub-13_loc_ses-04','sub-14_loc_ses-04','sub-15_loc_ses-04','FEB_25_sub-16_loc_ses-04', ...
                'FEB_25_sub-17_loc_ses-04','sub-18_loc_ses-04','sub-19_loc_ses-04'};
end
assert(numel(subjects)==numel(sessions), 'subjects and sessions must have same length.');

%% Extract hit rate per subject
% Loops over subjects and runs, loads propHit from each run's .mat file,
% and averages across runs to get one value per subject.
nS = numel(subjects);
perf_results = NaN(nS,1);

for s = 1:nS
    runDir = fullfile(ExpDir, subjects{s}, sessions{s}, 'Stimuli', 'parfiles');
    if ~isfolder(runDir)
        warning('Missing folder: %s (subject %s)', runDir, subjects{s});
        continue
    end

    mats = dir(fullfile(runDir, '*.mat'));
    if isempty(mats)
        warning('No .mat runs found in %s (subject %s)', runDir, subjects{s});
        continue
    end

    propHits = [];

    for k = 1:numel(mats)
        fpath = fullfile(runDir, mats(k).name);
        try
            S = load(fpath);
            % Try common field nestings
            if isfield(S, 'theData') && isfield(S.theData, 'propHit')
                val = S.theData.propHit;
            elseif isfield(S, 'propHit')
                val = S.propHit;
            else
                warning('propHit not found in %s (subject %s)', fpath, subjects{s});
                continue
            end

            % Convert from percentage to proportion if needed
            if val > 1 && val <= 100
                val = val / 100;
            end

            if ~isnumeric(val) || ~isscalar(val) || isnan(val)
                warning('Invalid propHit in %s (subject %s): %s', fpath, subjects{s}, mat2str(val));
                continue
            end

            propHits(end+1,1) = val; %#ok<AGROW>
        catch ME
            warning('Error loading %s: %s', fpath, ME.message);
        end
    end

    if ~isempty(propHits)
        perf_results(s) = mean(propHits, 'omitnan');
    else
        warning('No valid propHit values for subject %s', subjects{s});
    end
end

%% Group summary
n_valid   = sum(~isnan(perf_results));
mean_perf = mean(perf_results, 'omitnan');
sem_perf  = std(perf_results, 0, 'omitnan') / sqrt(n_valid);
fprintf('[%s] Performance: n = %d, mean = %.4f, SEM = %.4f\n', timepoint, n_valid, mean_perf, sem_perf);

%% Save
if ~exist(outDir, 'dir'); mkdir(outDir); end
outBase = sprintf('localizer_%s_perf', timepoint);
outMat  = fullfile(outDir, [outBase '.mat']);
save(outMat, 'perf_results');
fprintf('Saved: %s\n', outMat);
