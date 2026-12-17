clear all;
ExpDir = fullfile('/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/data');

% ================= session lists =================
emoji_ses01 = {'sub-01_emoji_ses-01' 'sub-02_emoji_ses-01' 'sub-03_emoji_ses-01' 'sub-04_emoji_ses-01' ...
    'sub-05_emoji_ses-01' 'sub-06_emoji_ses-01' 'sub-07_emoji_ses-01' 'sub-08_emoji_ses-01' ...
    'sub-09_emoji_ses-01' 'sub-12_emoji_ses-01' 'sub-13_emoji_ses-01' 'sub-14_emoji_ses-01' ...
    'sub-15_emoji_ses-01' 'sub-16_emoji_ses-01' 'sub-17_emoji_ses-01' 'sub-18_emoji_ses-01' ...
    'sub-19_emoji_ses-01'};

emoji_ses03 = strrep(emoji_ses01, '_ses-01', '_ses-03');

loc_ses02 = {'sub-01_loc_ses-02' 'sub-02_loc_ses-02' 'sub-03_loc_ses-02' 'sub-05_loc_ses-02' ...
    'sub-06_loc_ses-02' 'sub-07_loc_ses-02' 'sub-08_loc_ses-02' 'sub-09_loc_ses-02' ...
    'sub-13_loc_ses-02' 'sub-14_loc_ses-02' 'sub-15_loc_ses-02' ...
    'sub-16_loc_ses-02' 'sub-17_loc_ses-02' 'sub-19_loc_ses-02'};

loc_ses04 = {'sub-01_loc_ses-04' 'sub-02_loc_ses-04' 'sub-03_loc_ses-04' 'sub-05_loc_ses-04' ...
    'sub-06_loc_ses-04' 'sub-07_loc_ses-04' 'FEB_25_sub-08_loc_ses-04' 'FEB_25_sub-09_loc_ses-04' ...
    'sub-12_loc_ses-04' 'sub-13_loc_ses-04' 'sub-14_loc_ses-04' 'sub-15_loc_ses-04' ...
    'FEB_25_sub-16_loc_ses-04' 'FEB_25_sub-17_loc_ses-04' 'sub-19_loc_ses-04'};

% always drop sub-04 and sub-18 from loc sessions
dropLoc   = {'sub-04' 'sub-18'};
loc_ses02 = loc_ses02(~contains(loc_ses02, dropLoc));
loc_ses04 = loc_ses04(~contains(loc_ses04, dropLoc));

getSubj = @(sess) [regexp(sess, 'sub-\d+', 'match', 'once') '_emoji'];

% ================= 1) ses-04: make lh_mOTS_words_odd_disk =================
radius = 4.5;   % mm
for s = 1:numel(loc_ses04)
    sess = loc_ses04{s};
    try
        cd(fullfile(ExpDir, getSubj(sess), sess));
        hG  = initHiddenGray(5, 1, {'lh_mOTS_words_odd'});
        hG2 = makeROIdiskGray(hG, radius, 'lh_mOTS_words_odd_disk', [], [], 'roi');
        saveROI(hG2, hG2.ROIs(hG2.selectedROI), 1, 1);   % local = this session's Gray/ROIs, overwrite
        vol = size(hG2.ROIs(hG2.selectedROI).coords, 2) * prod(viewGet(hG2, 'mmpervox'));
        fprintf('%s: lh_mOTS_words_odd_disk saved, %.1f mm^3\n', sess, vol);
    catch err
        fprintf(2, '%s: FAILED - %s\n', sess, err.message);
    end
end

% ================= 2) copy existing lh_mOTS_words_disk =================
roiFile = 'lh_mOTS_words_disk.mat';
targets = [loc_ses02, emoji_ses01, emoji_ses03];

for s = 1:numel(targets)
    sess = targets{s};
    subj = getSubj(sess);
    try
        % find the existing ROI anywhere in this subject's folder
        hits = dir(fullfile(ExpDir, subj, '**', roiFile));
        if isempty(hits)
            error('no %s found under %s', roiFile, subj);
        end
        src = fullfile(hits(1).folder, hits(1).name);
        if numel(hits) > 1
            fprintf('%s: %d copies found, using %s\n', sess, numel(hits), src);
        end

        destDir = fullfile(ExpDir, subj, sess, 'Gray', 'ROIs');
        if ~exist(destDir, 'dir'), mkdir(destDir); end
        dest = fullfile(destDir, roiFile);

        if strcmp(src, dest)
            fprintf('%s: already there\n', sess);
        else
            copyfile(src, dest, 'f');
            fprintf('%s: copied %s\n', sess, roiFile);
        end
    catch err
        fprintf(2, '%s: FAILED - %s\n', sess, err.message);
    end
end