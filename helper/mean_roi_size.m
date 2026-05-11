clear all;
close all

ExpDir = '/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/data/';

subjectSessions = {
    'sub-01_emoji/sub-01_loc_ses-04'
    'sub-02_emoji/sub-02_loc_ses-04'
    'sub-03_emoji/sub-03_loc_ses-04'
    'sub-04_emoji/FEB_25_sub-04_loc_ses-04'
    'sub-05_emoji/sub-05_loc_ses-04'
    'sub-06_emoji/sub-06_loc_ses-04'
    'sub-07_emoji/sub-07_loc_ses-04'
    'sub-08_emoji/FEB_25_sub-08_loc_ses-04'
    'sub-09_emoji/FEB_25_sub-09_loc_ses-04'
    'sub-12_emoji/sub-12_loc_ses-04'
    'sub-13_emoji/sub-13_loc_ses-04'
    'sub-14_emoji/sub-14_loc_ses-04'
    'sub-15_emoji/sub-15_loc_ses-04'
    'sub-16_emoji/FEB_25_sub-16_loc_ses-04'
    'sub-17_emoji/FEB_25_sub-17_loc_ses-04'
    'sub-18_emoji/FEB_25_sub-18_loc_ses-04'
    'sub-19_emoji/sub-19_loc_ses-04'
};

rois = {'lh_OTS_limbs_odd'};
for s = 1:length(subjectSessions)
    for r = 1:length(rois)
        cd(fullfile(ExpDir, subjectSessions{s}));
        hG = initHiddenGray(4, 1, rois{r});
        if isempty(hG.ROIs)
            roisize(s,r) = nan;
        else
            roisize(s,r) = size(hG.ROIs(1).coords, 2);
        end
        close all;
        clear hG;
    end
end
for i=1:length(rois)
roisize(s+1,i)=nanmean(roisize(1:s,i))
roisize(s+2,i)=nanstd(roisize(1:s,i))
roisize(s+3,i)=nnz(~isnan(roisize(1:s,i)))
roisize(s+4,i)=sqrt(roisize(s+3,i))
roisize(s+5,i)=(roisize(s+2,i)/roisize(s+4,i))
end

 ind=nnz(~isnan(roisize(1:s,1)))

resultsDir = '/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/';

if ~exist(fullfile(resultsDir, char(rois)))
    mkdir(fullfile(resultsDir, char(rois)));
end

cd(fullfile(resultsDir, char(rois)));
save('roisize.mat', 'roisize')

for i = 1:17
    fprintf('sub %d: %.0f\n', i, roisize(i));
end
fprintf('mean: %.2f\n', roisize(18));
fprintf('std: %.2f\n', roisize(19));
fprintf('n: %.0f\n', roisize(20));
fprintf('sqrt(n): %.2f\n', roisize(21));
fprintf('SE: %.2f\n', roisize(22));