clear all;

ExpDir = '/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/data/';

subjects = {'sub-01_emoji' 'sub-02_emoji' 'sub-03_emoji' 'sub-04_emoji' 'sub-05_emoji'...
            'sub-06_emoji' 'sub-07_emoji' 'sub-08_emoji' 'sub-09_emoji' 'sub-12_emoji'...
            'sub-13_emoji' 'sub-14_emoji' 'sub-15_emoji' 'sub-16_emoji' 'sub-17_emoji'...
            'sub-18_emoji' 'sub-19_emoji'};

sessions = {'sub-01_loc_ses-04' 'sub-02_loc_ses-04' 'sub-03_loc_ses-04' 'FEB_25_sub-04_loc_ses-04' 'sub-05_loc_ses-04'...
            'sub-06_loc_ses-04' 'sub-07_loc_ses-04' 'FEB_25_sub-08_loc_ses-04' 'FEB_25_sub-09_loc_ses-04' 'sub-12_loc_ses-04'...
            'sub-13_loc_ses-04' 'sub-14_loc_ses-04' 'sub-15_loc_ses-04' 'FEB_25_sub-16_loc_ses-04' 'FEB_25_sub-17_loc_ses-04'...
            'FEB_25_sub-18_loc_ses-04' 'sub-19_loc_ses-04'};

rois = {'lh_mOTS_words'};

outDir = ExpDir;
cnt = 0;
coords = [];

for s = 1:length(sessions)
    cd(fullfile(ExpDir, subjects{s}, sessions{s}));
    hG = initHiddenGray(5, 1, rois);
    if size(hG.ROIs, 2) > 0
        cnt = cnt + 1;
        coords(cnt, 1) = s;
        coords(cnt, 2:4) = vol2talairachVolume(hG, 1);
    end
end

% Summary stats
coords(cnt+1, :) = mean(coords(1:cnt, :));
coords(cnt+1, 1) = 0;
coords(cnt+2, :) = std(coords(1:cnt, :)) / sqrt(cnt);
coords(cnt+2, 1) = 0;

% Print results
fprintf('\n===== MNI COORDINATES: %s =====\n', rois{1});
fprintf('%-10s %-10s %-10s %-10s\n', 'Subject', 'X', 'Y', 'Z');
for i = 1:cnt
    fprintf('%-10s %-10.2f %-10.2f %-10.2f\n', subjects{coords(i,1)}, coords(i,2), coords(i,3), coords(i,4));
end
fprintf('\nMean:  X=%.2f  Y=%.2f  Z=%.2f\n', coords(cnt+1,2), coords(cnt+1,3), coords(cnt+1,4));
fprintf('SE:    X=%.2f  Y=%.2f  Z=%.2f\n', coords(cnt+2,2), coords(cnt+2,3), coords(cnt+2,4));

% Save
cd(outDir);
outname = [rois{1} '_mni_coords.mat'];
save(outname, 'coords');
fprintf('\nSaved to %s\n', outname);