%%% Create overlap ROIs — Experiment 2 (symbolic language / emoji task)
%
% Intersects pairs of mrVista ROIs within each subject and saves the
% shared voxels as a new ROI. Each base ROI is intersected with a list of
% other ROIs (word, language task, limb and face ROIs).
%
% Labels: words = word-selective, lingu = language task,
%         limbs = limb-selective, faces = face-selective;
%         t1 = before, t2 = after first grade
%         (lh_OTS_limbs, lh_mFus_faces and lh_pFus_faces are the t2 ROIs)
%
% Input:  mrVista ROI .mat files in <subject>/<session>/3DAnatomy/ROIs
% Output: overlap ROIs saved as .mat files in the same folder
%
% Existing output files are skipped, not overwritten — delete or move old
% files before re-running. Missing ROIs and empty overlaps give a warning.

%% USER SETTINGS
% Directory containing the subject folders
baseDir = 'path/to/your/data';

% Index of the first subject to process (1 = all subjects)
firstSubject = 2;

% Subject folders and matching localizer sessions (same order)
subjects = { ...
    'sub-01_emoji', 'sub-02_emoji', 'sub-03_emoji', ...
    'sub-04_emoji', 'sub-05_emoji', 'sub-06_emoji', ...
    'sub-07_emoji', 'sub-08_emoji', 'sub-09_emoji', ...
    'sub-12_emoji', 'sub-13_emoji', 'sub-14_emoji', ...
    'sub-15_emoji', 'sub-16_emoji', 'sub-17_emoji', ...
    'sub-18_emoji', 'sub-19_emoji'};
sessions = { ...
    'sub-01_loc_ses-04', 'sub-02_loc_ses-04', 'sub-03_loc_ses-04', ...
    'FEB_25_sub-04_loc_ses-04', 'sub-05_loc_ses-04', 'sub-06_loc_ses-04', ...
    'sub-07_loc_ses-04', 'FEB_25_sub-08_loc_ses-04', 'FEB_25_sub-09_loc_ses-04', ...
    'sub-12_loc_ses-04', 'sub-13_loc_ses-04', 'sub-14_loc_ses-04', ...
    'sub-15_loc_ses-04', 'FEB_25_sub-16_loc_ses-04', 'FEB_25_sub-17_loc_ses-04', ...
    'FEB_25_sub-18_loc_ses-04', 'sub-19_loc_ses-04'};

assert(numel(subjects) == numel(sessions), ...
    'There must be one session entry per subject.');

%% Define overlaps
% One block per base ROI. Each row: other ROI, output ROI name
overlaps = struct('base', {}, 'pairs', {});

overlaps(end+1).base = 'lh_mOTS_words';
overlaps(end).pairs = {
    'lh_pOTS_words',    'lh_mOTS_words_pOTS_words_overlap'
    'lh_mOTS_lingu_t1', 'lh_mOTS_words_lingu_t1_overlap'
    'lh_mOTS_lingu_t2', 'lh_mOTS_words_lingu_t2_overlap'
    'lh_mOTS_limbs_t1', 'lh_mOTS_words_limbs_t1_overlap'
    'lh_OTS_limbs',     'lh_mOTS_words_limbs_t2_overlap'
    'lh_mFus_faces_t1', 'lh_mOTS_words_mFus_faces_t1_overlap'
    'lh_mFus_faces',    'lh_mOTS_words_pFus_faces_t2_overlap'
};

overlaps(end+1).base = 'lh_pOTS_words';
overlaps(end).pairs = {
    'lh_mOTS_words',    'lh_pOTS_words_mOTS_words_overlap'
    'lh_mOTS_lingu_t1', 'lh_pOTS_words_lingu_t1_overlap'
    'lh_mOTS_lingu_t2', 'lh_pOTS_words_lingu_t2_overlap'
    'lh_pFus_faces_t1', 'lh_pOTS_words_pFus_faces_t1_overlap'
    'lh_pFus_faces',    'lh_pOTS_words_pFus_faces_t2_overlap'
    'lh_mOTS_limbs_t1', 'lh_pOTS_words_limbs_t1_overlap'
    'lh_OTS_limbs',     'lh_pOTS_words_limbs_t2_overlap'
};

overlaps(end+1).base = 'lh_mOTS_lingu_t1';
overlaps(end).pairs = {
    'lh_mOTS_words',    'lh_mOTS_lingu_t1_mOTS_words_overlap'
    'lh_pOTS_words',    'lh_mOTS_lingu_t1_pOTS_words_overlap'
    'lh_mOTS_lingu_t2', 'lh_mOTS_lingu_t1_lingu_t2_overlap'
    'lh_mOTS_limbs_t1', 'lh_mOTS_lingu_t1_limbs_t1_overlap'
    'lh_OTS_limbs',     'lh_mOTS_lingu_t1_limbs_t2_overlap'
    'lh_mFus_faces_t1', 'lh_mOTS_lingu_t1_faces_t1_overlap'
    'lh_mFus_faces',    'lh_mOTS_lingu_t1_faces_t2_overlap'
};

overlaps(end+1).base = 'lh_mOTS_lingu_t2';
overlaps(end).pairs = {
    'lh_mOTS_words',    'lh_mOTS_lingu_t2_mOTS_words_overlap'
    'lh_pOTS_words',    'lh_mOTS_lingu_t2_pOTS_words_overlap'
    'lh_mOTS_lingu_t1', 'lh_mOTS_lingu_t2_lingu_t1_overlap'
    'lh_mOTS_limbs_t1', 'lh_mOTS_lingu_t2_limbs_t1_overlap'
    'lh_OTS_limbs',     'lh_mOTS_lingu_t2_limbs_t2_overlap'
    'lh_mFus_faces_t1', 'lh_mOTS_lingu_t2_faces_t1_overlap'
    'lh_mFus_faces',    'lh_mOTS_lingu_t2_faces_t2_overlap'
};

overlaps(end+1).base = 'lh_mOTS_limbs_t1';
overlaps(end).pairs = {
    'lh_OTS_limbs',     'lh_mOTS_limbs_t1_limbs_t2_overlap'
};

%% Create overlap ROIs for each subject
for k = firstSubject:numel(sessions)

    roiDir = fullfile(baseDir, subjects{k}, sessions{k}, ...
                      '3DAnatomy', 'ROIs');

    if ~isfolder(roiDir)
        warning('ROI folder not found; skipping: %s', roiDir);
        continue
    end

    for b = 1:numel(overlaps)
        baseName = overlaps(b).base;
        pairs    = overlaps(b).pairs;

        baseFile = fullfile(roiDir, [baseName '.mat']);

        if ~isfile(baseFile)
            warning('Base ROI missing; skipping %s for %s: %s', ...
                baseName, subjects{k}, baseFile);
            continue
        end

        baseROI = loadMrVistaROI(baseFile);

        for p = 1:size(pairs, 1)
            otherName  = pairs{p, 1};
            outputName = pairs{p, 2};

            otherFile = fullfile(roiDir, [otherName '.mat']);

            if ~isfile(otherFile)
                warning('Source ROI missing; skipping %s for %s: %s', ...
                    otherName, subjects{k}, otherFile);
                continue
            end

            otherROI = loadMrVistaROI(otherFile);

            % Convert coordinates from 3-by-N to N-by-3 for intersection
            c1 = double(baseROI.coords');
            c2 = double(otherROI.coords');

            overlapCoords = intersect(c1, c2, 'rows');

            if isempty(overlapCoords)
                warning('%s ∩ %s is empty for %s; not saving.', ...
                    baseName, otherName, subjects{k});
                continue
            end

            % Keep the base ROI metadata, replacing its name and coordinates
            outROI = baseROI;
            outROI.name = outputName;
            outROI.coords = overlapCoords';

            outFile = fullfile(roiDir, [outputName '.mat']);

            if isfile(outFile)
                warning('Output already exists; skipping: %s', outFile);
                continue
            end

            ROI = outROI; %#ok<NASGU>
            save(outFile, 'ROI');

            fprintf('Saved %s (%d overlapping voxels)\n', ...
                outFile, size(overlapCoords, 1));
        end
    end
end

%% Helper function — loadMrVistaROI
% Loads a mrVista ROI file and checks that it contains 3-by-N coordinates.
function roi = loadMrVistaROI(fileName)
    S = load(fileName);

    if ~isfield(S, 'ROI') || ~isstruct(S.ROI)
        error('File does not contain a struct variable named ROI: %s', ...
            fileName);
    end

    roi = S.ROI;

    if ~isfield(roi, 'coords')
        error('ROI struct has no coords field: %s', fileName);
    end

    if size(roi.coords, 1) ~= 3
        error('Expected ROI.coords to be 3-by-N: %s', fileName);
    end
end