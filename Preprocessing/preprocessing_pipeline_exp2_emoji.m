%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% preprocessing_pipeline_exp2.m
%
% Preprocesses fMRI neuroimaging data for Experiment 2 (symbolic language
% / emoji task) for one subject/session, using mrVista and FreeSurfer.
%
% Experiment 2 design:
%   Children viewed pairs of visual symbols (emoji-like compound nouns) and
%   performed either:
%     - Language task: judge whether the pair forms a meaningful German
%                      compound noun (e.g. TREE + HOUSE = meaningful)
%     - Color task:    judge whether the two symbols share the same color hue
%
% Contrasts estimated here:
%   01_read_vs_color      — language task > color task
%   02_color_vs_read      — color task > language task
%   03_match_vs_mismatch  — matching pairs > mismatching pairs
%   04_mismatch_vs_match  — mismatching pairs > matching pairs
%
% IMPORTANT — T1 anatomy:
%   Do NOT run a new FreeSurfer recon for this session. Instead, copy the
%   T1 NIfTI and class file directly from the longitudinal FreeSurfer
%   pipeline output used for Experiment 1. See the T1 COPY section below.
%
% Pipeline steps:
%   1. Directory setup (mrVista session + anatomy folders)
%   2. Copy T1 NIfTI and class file from the longitudinal Exp 1 recon
%   3. mrVista session initialization, slice-time correction, and
%      within-scan motion compensation
%   4. Between-scan motion compensation
%   5. Mean map and tSNR map computation (data quality check)
%   6. GLM fitting (all runs / odd runs / even runs)
%   7. Contrast computation
%   8. Inplane-to-volume alignment
%   9. Conversion of mrVista maps to FreeSurfer surface space
%
% After this script has run you can visualize parameter maps in Freeview
% and define functional ROIs in mrVista mrMesh.
%
% Dependencies:
%   - mrVista toolbox  (https://github.com/vistalab/vistasoft)
%   - FreeSurfer       (https://surfer.nmr.mgh.harvard.edu/)
%   - SPM              (https://www.fil.ion.ucl.ac.uk/spm/)
%   - Dawn's preprocessing helper functions (newPreprocPipeline)
%
% Usage:
%   Edit the USER SETTINGS section below, then run section by section
%   using MATLAB cell execution (Ctrl+Enter per %% block).
%
% Authors: Alexia Dalski, Mareike Grotheer lab, Philipps-Universität Marburg
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clear all
close all

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% USER SETTINGS — edit this section for each subject/session
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Root directory where all project data live
storage_prefix = '/path/to/data';

% Subject / session identifiers
% subID      : label used for the mrVista session folder for this Exp 2 session
% fsSession  : FreeSurfer session ID for the corresponding Exp 1 longitudinal
%              recon — the T1 and class file will be copied from there
subID     = 'sub-XX_ses-XX';
fsSession = 'sub-XX_ses-XX_t1';    % FreeSurfer recon ID from Exp 1 pipeline

% Top-level directory for this subject's mrVista Exp 2 data
vistaRootDir = fullfile(storage_prefix, 'data', subID);

% FreeSurfer subjects directory (contains the Exp 1 longitudinal recon)
freesurferDir = fullfile(storage_prefix, 'freesurfer', 'subjects');

% Path to Dawn's helper preprocessing functions
preprocCodePath = fullfile(storage_prefix, 'code', 'newPreprocPipeline');

% Date string appended to parfile names — update to match your scan date
% Format: DD-Mon-YYYY  e.g. '26-Aug-2023'
parfileDate = 'DD-Mon-YYYY';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% GLM / SCAN PARAMETERS — update if your session design differs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clipFrames = 12;   % TRs clipped from the start of each run
                   % (removes initial scanner equilibration volumes)
nSlices    = 42;   % Number of axial fMRI slices per volume

% Labels for each run in chronological order (used by mrVista)
annotations = {'r1'; 'r2'; 'r3'; 'r4'};
nScans      = length(annotations);

% Scan groupings for GLM fitting:
%   Group 1 = all runs, Group 2 = odd runs only, Group 3 = even runs only
%   The odd/even split enables an independent split-half for ROI definition
%   without circularity (ROIs defined on odd runs, responses extracted from
%   even runs, or vice versa)
scanGroups = {[1 2 3 4], [1 3], [2 4]};
nGroups    = length(scanGroups);

% Frames (TRs) per block for each scan group
framesPerBlock = [4 4 4];

% Order in which to fit GLMs (index into scanGroups)
glmOrder = [1 2 3];

% Human-readable names for each GLM (used for output folder naming)
GLM_names = {'all_runs', 'odd_runs_only', 'even_runs_only'};

% Parfile naming convention:
%   Full name = parStemA + parStemB + parStemC{run} + parStemD
parStemA = 'script_';
parStemB = 'emoji_study';
parStemC = {'_run1', '_run2', '_run3', '_run4'};  % one entry per run
parStemD = ['_' parfileDate '.par'];               % date suffix

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% CONTRASTS
% Experiment 2 condition codes:
%   0 = baseline
%   4 = language task, matching pair   (meaningful compound noun)
%   5 = language task, mismatching pair (meaningless compound noun)
%   6 = color task, matching pair      (same color hue)
%   7 = color task, mismatching pair   (different color hue)
%
% Each row of 'active' and 'control' defines one contrast.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

contrastNames = {'01_read_vs_color', '02_color_vs_read', ...
                 '03_match_vs_mismatch', '04_mismatch_vs_match'};

% Active conditions (numerator of the contrast)
active  = [4 5; ...   % language task (both match + mismatch) > color task
           6 7; ...   % color task > language task
           4 6; ...   % matching pairs (both tasks) > mismatching pairs
           5 7];      % mismatching pairs > matching pairs

% Control conditions (denominator of the contrast)
control = [6 7; ...   % (vs color task)
           4 5; ...   % (vs language task)
           5 7; ...   % (vs mismatching)
           4 6];      % (vs matching)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% SETUP — add code paths, set FreeSurfer environment, create directories
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Add mrVista helper functions (Dawn's preprocessing pipeline)
addpath(genpath(preprocCodePath))

% Point FreeSurfer to the subjects directory
setenv('SUBJECTS_DIR', freesurferDir)

% --- Build mrVista session directory ---
vistaDir = fullfile(vistaRootDir, subID);
if ~exist(vistaDir, 'dir')
    fprintf('Creating mrVista session directory: %s\n', vistaDir)
    mkdir(vistaDir)
end

% --- Build anatomy directory ---
anatDir = fullfile(vistaDir, '3DAnatomy');
if ~exist(anatDir, 'dir')
    fprintf('Creating anatomy directory: %s\n', anatDir)
    mkdir(anatDir)
end

% --- Build parfile paths ---
sessionPath = vistaDir;
for p = 1:nScans
    parfiles{p,1} = fullfile(sessionPath, 'Stimuli', 'parfiles', ...
                             [parStemA parStemB parStemC{p} parStemD]);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% T1 ANATOMY COPY
% Copy the T1 NIfTI and class file from the longitudinal FreeSurfer recon
% produced during Experiment 1 preprocessing. We do NOT run a new
% FreeSurfer recon for Experiment 2 — both timepoints share the same
% anatomical reference frame from the longitudinal pipeline.
%
% Source:  freesurferDir / fsSession / nifti /
% Dest:    anatDir  (this session's 3DAnatomy folder)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

exp1NiftiDir = fullfile(freesurferDir, fsSession, 'nifti');

t1Source    = fullfile(exp1NiftiDir, 't1.nii.gz');
classSource = fullfile(exp1NiftiDir, 't1_class.nii.gz');   % corrected class file

% Verify that source files exist before copying
if ~exist(t1Source, 'file')
    error('T1 file not found at: %s\nMake sure Exp 1 preprocessing is complete.', t1Source)
end
if ~exist(classSource, 'file')
    error('Class file not found at: %s\nMake sure itkGray correction is done.', classSource)
end

copyfile(t1Source,    anatDir)
copyfile(classSource, anatDir)
fprintf('T1 and class file copied from Exp 1 recon to: %s\n', anatDir)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% mrVista SESSION INITIALIZATION
% Initializes the mrVista session, applies slice-time correction, and
% runs within-scan motion compensation
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd(vistaDir)
sessionPath = pwd;

% Set default GLM parameters
erParams         = er_defaultParams;
erParams.detrend = -1;  % linear detrending
erParams.glmHRF  = 3;   % SPM difference-of-gammas HRF

mrAuto_initializeSession(sessionPath, annotations, clipFrames, parfiles, scanGroups, nSlices);
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% BETWEEN-SCAN MOTION COMPENSATION
% Aligns all runs to a common reference scan to correct for head movement
% between runs. Output stored in 'MotionComp_RefScan1' data type.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

baseScan = 1;   % run used as the alignment reference
hI = initHiddenInplane('MotionComp', 1);
hI = mrAuto_betweenScanMotComp(hI, 'MotionComp_RefScan1', baseScan, 1:nScans);
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% MEAN MAP AND tSNR MAP
% Computes mean signal and temporal SNR maps. Inspect these before
% proceeding — low tSNR or obvious artifacts may indicate motion or
% hardware issues that warrant re-collection.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

hI = initHiddenInplane('MotionComp_RefScan1', 1);
hI = computeMeanMap(hI, 0);
hI = computetSNRMap(hI, 0);
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% SCAN GROUPING AND GLM PARAMETER ASSIGNMENT
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for g = 1:nGroups
    clear hI;
    hI = initHiddenInplane('MotionComp_RefScan1', scanGroups{g}(1));
    hI = er_groupScans(hI, scanGroups{g});
    erParams.eventsPerBlock = framesPerBlock(g);
    er_setParams(hI, erParams);
end
clear hI;

% Assign parfiles (stimulus timing files) to each scan
hI = initHiddenInplane('MotionComp_RefScan1', 1);
hI = er_assignParfilesToScans(hI, 1:nScans, parfiles);
clear hI;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% GLM FITTING AND CONTRAST COMPUTATION
% Fits a GLM for each scan group and computes the specified contrasts.
% Three GLMs are estimated: all runs, odd runs only, even runs only.
% The odd/even split is used later to avoid circularity in ROI-based
% analyses (ROIs defined on one half, responses extracted from the other).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for g = 1:nGroups
    clear hI;
    hI = initHiddenInplane('MotionComp_RefScan1', scanGroups{glmOrder(g)}(1));
    erParams = er_getParams(hI, scanGroups{glmOrder(g)}(1), 'MotionComp_RefScan1');
    erParams.annotation    = GLM_names{g};
    erParams.lowPassFilter = 0;
    hI = applyGlm(hI, 'MotionComp_RefScan1', scanGroups{glmOrder(g)}, erParams);
end
mrAuto_computeContrasts(sessionPath, 1:nGroups, active, control, contrastNames);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% INPLANE-TO-VOLUME ALIGNMENT
% Aligns the inplane (functional) anatomy to the 3D volume T1 anatomy.
% This step is interactive — use the mrVista alignment GUI (rxAlign).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

rxAlign;
setVAnatomyPath(fullfile(anatDir, 't1.nii.gz'));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% INSTALL SEGMENTATION AND TRANSFORM TO GRAY MATTER SPACE
% Projects functional data from inplane space to the 3D gray matter volume
% defined by the segmentation (t1_class.nii.gz copied from Exp 1).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

convertInplane2Gray(vistaRootDir, subID);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% CONVERT mrVista MAPS TO FreeSurfer SURFACE SPACE
% Projects the estimated parameter maps (betas, contrasts) from mrVista
% volume space onto the FreeSurfer cortical surface for visualization in
% Freeview and ROI definition in mrMesh.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Build the registration .dat file linking mrVista volume to FreeSurfer
createRegisterDat(fullfile(anatDir, 't1.nii.gz'), freesurferDir, fsSession)

% Project contrast maps to the FreeSurfer surface
convertMrVParams2FS(freesurferDir, fsSession, vistaRootDir, subID, contrastNames)

% Smooth the projected maps (smooth = 1 matches earlier pipeline stages)
smooth = 1;
mrvParams2fs(fullfile(vistaRootDir, subID), ...
             fullfile(freesurferDir, fsSession), ...
             smooth, contrastNames)

