%%% Repeated-measures ANOVA on selectivity indices (SIs)
% Within-subject factors:
%   time  : t1, t2
%   match : match, mismatch
%
% Response: linguistic SI (linguistic vs. color)

%% USER SETTINGS
baseDir = '/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/newPreprocPipeline/Betas_sems_extracted';
ROI     = "lh_mOTS_words";

%% Load SIs
tmp = load(fullfile(baseDir, ROI + "_SI_lingu_vs_color_emoji_t1_match.mat"));
SI_t1_match = tmp.lingu_vs_color_emoji_t1_match;

tmp = load(fullfile(baseDir, ROI + "_SI_lingu_vs_color_emoji_t1_mismatch.mat"));
SI_t1_mismatch = tmp.lingu_vs_color_emoji_t1_mismatch;

tmp = load(fullfile(baseDir, ROI + "_SI_lingu_vs_color_emoji_t2_match.mat"));
SI_t2_match = tmp.lingu_vs_color_emoji_t2_match;

tmp = load(fullfile(baseDir, ROI + "_SI_lingu_vs_color_emoji_t2_mismatch.mat"));
SI_t2_mismatch = tmp.lingu_vs_color_emoji_t2_mismatch;

%% Arrange observations
% Each variable should contain one value per subject, with subjects in
% the same order across all four files.
data = [SI_t1_match(:), ...
        SI_t1_mismatch(:), ...
        SI_t2_match(:), ...
        SI_t2_mismatch(:)];

% Columns: t1_match, t1_mismatch, t2_match, t2_mismatch
table_for_rmANOVA = array2table(data, ...
    'VariableNames', {'t1_match', 't1_mismatch', ...
                      't2_match', 't2_mismatch'});

%% Repeated-measures ANOVA: time × match
WithinDesign = table( ...
    categorical(["t1"; "t1"; "t2"; "t2"]), ...
    categorical(["match"; "mismatch"; "match"; "mismatch"]), ...
    'VariableNames', {'time', 'match'});

rm = fitrm(table_for_rmANOVA, ...
    't1_match,t1_mismatch,t2_match,t2_mismatch ~ 1', ...
    'WithinDesign', WithinDesign);

ranovatable = ranova(rm, 'WithinModel', 'time*match');
disp(ranovatable);

%% Optional post-hoc comparisons
% Compare match vs. mismatch separately at each timepoint:
multcompare(rm, 'match', 'by', 'time', 'ComparisonType', 'tukey-kramer');

% Compare t1 vs. t2 separately for match and mismatch:
multcompare(rm, 'time', 'by', 'match', 'ComparisonType', 'tukey-kramer');


%% One-sample t-tests: is each SI greater than 0?
conditionNames = {'t1_match', 't1_mismatch', ...
                  't2_match', 't2_mismatch'};

nConditions = numel(conditionNames);
p = nan(nConditions, 1);
tStat = nan(nConditions, 1);
df = nan(nConditions, 1);
meanSI = nan(nConditions, 1);
n = nan(nConditions, 1);

for k = 1:nConditions
    x = data(:, k);
    x = x(isfinite(x));  % Exclude NaN/Inf values

    [~, p(k), ~, stats] = ttest(x, 0, 'Tail', 'right');

    meanSI(k) = mean(x);
    n(k) = numel(x);
    tStat(k) = stats.tstat;
    df(k) = stats.df;
end

tTestResults = table(conditionNames', n, meanSI, tStat, df, p, ...
    'VariableNames', {'Condition', 'N', 'MeanSI', 'tStat', 'df', 'pValue'});

disp(tTestResults);
