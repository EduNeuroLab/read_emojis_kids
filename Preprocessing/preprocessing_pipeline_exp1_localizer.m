%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% preprocessing_pipeline.m
%
% Preprocesses fMRI neuroimaging data for one subject/session using a
% combination of mrVista and FreeSurfer functions. The pipeline covers:
%   1. Directory setup (mrVista session + anatomy folders)
%   2. T1 conversion from FreeSurfer .mgz to NIfTI
%   3. Class file (tissue segmentation) creation and manual correction
%   4. mrVista session initialization, slice-time correction, motion
%      compensation (within- and between-scan)
%   5. GLM fitting and contrast computation (per scan group)
%   6. Inplane-to-volume alignment
%   7. Conversion of mrVista parameter maps to FreeSurfer surface space
%
% After this script has run you can draw ROIs in Freeview or mrVista mrMesh.
%
% Dependencies:
%   - mrVista toolbox  (https://github.com/vistalab/vistasoft)
%   - FreeSurfer       (https://surfer.nmr.mgh.harvard.edu/)
%   - SPM              (https://www.fil.ion.ucl.ac.uk/spm/)
%   - itkGray          (for manual segmentation correction)
%   - Dawn's preprocessing helper functions (newPreprocPipeline)
%
% Usage:
%   Edit the USER SETTINGS section below, then run the script section by
%   section (the %% breaks allow cell-by-cell execution in the MATLAB
%   editor).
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
% subID        : label used for the mrVista session folder
% fsSession    : FreeSurfer longitudinal session ID  (template.long.base)
% longiID      : FreeSurfer longitudinal timepoint ID (e.g. first timepoint)
% baseID       : FreeSurfer base/template ID
subID     = 'sub-XX_loc_ses-XX';          % e.g. 'sub-05_loc_ses-04'
fsSession = 'sub-XX_emoji_f.long.sub-XX_emoji_j';
longiID   = 'sub-XX_emoji_f';             % longitudinal (first scan) ID
baseID    = 'sub-XX_emoji_j';             % base (template) ID

% Top-level directory for this subject's mrVista data
vistaRootDir = fullfile(storage_prefix, 'data', subID);

% FreeSurfer subjects directory (the folder that contains all recons)
freesurferDir = fullfile('/home', 'scratch', 'freesurfer', 'subjects');

% Path to itkGray executable (used for manual segmentation correction)
itkGrayPath = fullfile(storage_prefix, 'itkgray');

% Path to Dawn's helper preprocessing functions
preprocCodePath = fullfile(storage_prefix, 'code', 'newPreprocPipeline');

% Date string appended to parfile names — update to match your scan date
% Format: DD-Mon-YYYY  e.g. '29-Jul-2024'
parfileDate = 'DD-Mon-YYYY';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% GLM / SCAN PARAMETERS — update if your session design differs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clipFrames    = 12;   % Number of TRs clipped from the start of each run
                      % (removes initial scanner equilibration volumes)
nSlices       = 42;   % Number of axial fMRI slices per volume

% Labels for each run in chronological order (used by mrVista)
annotations = {'r1'; 'r2'; 'r3'; 'r4'};
nScans      = length(annotations);

% Scan groupings for GLM fitting:
%   Group 1 = all runs, Group 2 = odd runs only, Group 3 = even runs only
%   Odd/even split allows an independent split-half for ROI definition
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
parStemB = 'fLoc_oddball';
parStemC = {'_run1', '_run2', '_run3', '_run4'};  % one entry per run
parStemD = ['_' parfileDate '.par'];               % date suffix

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% CONTRASTS
% Each row defines one contrast. Condition codes (Experiment 1):
%   0 = baseline
%   1 = word (grayscale)       2 = word (colored)
%   3 = limb (grayscale)       4 = limb (colored)
%   5 = face (grayscale)       6 = face (colored)
%   7 = house (grayscale)      8 = house (colored)
%   9 = object (grayscale)    10 = object (colored)
%
% NOTE: Use the t2 (after first grade) contrast names for post-school
%       sessions and t1 names for pre-school sessions (see commented line).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Contrast names — suffix '_f' denotes the after-school (first grade) scan
% For before-school (t1) sessions, use:
% contrastNames = {'01_words_vs_all' '02_face_vs_all' '03_color_vs_gray' ...
%                  '04_limbs_vs_all' '05_houses_vs_all' '06_instrument_vs_all'};
contrastNames = {'01_words_vs_all_f'   '02_face_vs_all_f'  '03_color_vs_gray_f' ...
                 '04_limbs_vs_all_f'   '05_houses_vs_all_f' '06_instrument_vs_all_f'};

% Active conditions for each contrast (NaN pads rows to equal length)
active  = [1 2 nan nan nan nan nan nan; ...  % words vs all
           5 6 nan nan nan nan nan nan; ...  % faces vs all
           2 4 6   8  10 nan nan nan; ...   % colored vs grayscale
           3 4 nan nan nan nan nan nan; ...  % limbs vs all
           7 8 nan nan nan nan nan nan; ...  % houses vs all
           9 10 nan nan nan nan nan nan];    % objects vs all

% Control conditions for each contrast (all remaining conditions)
control = [3 4 5 6 7 8 9 10; ...  % words vs all   → everything else
           1 2 3 4 7 8 9 10; ...  % faces vs all   → everything else
           1 3 5 7 9 nan nan nan; ... % colored vs gray → grayscale only
           1 2 5 6 7 8 9 10; ...  % limbs vs all   → everything else
           1 2 3 4 5 6 9 10; ...  % houses vs all  → everything else
           1 2 3 4 5 6 7  8];     % objects vs all → everything else

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% SETUP — add code paths and create directories
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Add mrVista helper functions (Dawn's preprocessing pipeline)
addpath(genpath(preprocCodePath))

% --- Build mrVista session directory ---
vistaDir = fullfile(vistaRootDir, subID);
if ~exist(vistaDir, 'dir')
    fprintf('Creating mrVista session directory: %s\n', vistaDir)
    mkdir(vistaDir)
end

% --- Build anatomy directory (holds T1 NIfTI and class file) ---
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
%% T1 CONVERSION — FreeSurfer .mgz → NIfTI (for mrVista)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Full path to the FreeSurfer longitudinal session folder
freesurferDir_sub = fullfile(freesurferDir, fsSession);
cd(freesurferDir_sub)

T1.mgz = './mri/T1.mgz';         % Input:  FreeSurfer T1
T1.nii = './nifti/t1.nii.gz';    % Output: NIfTI T1

if ~exist('nifti', 'dir')
    mkdir('nifti');
end

% Convert T1.mgz to NIfTI using nearest-neighbor resampling in RAS space
prompt = 'File already exists. Overwrite? (1 = yes, 2 = no): ';
if exist(T1.nii, 'file')
    x = input(prompt);
    if x == 1
        delete './nifti/t1.nii.gz'
        system(sprintf('mri_convert --resample_type nearest --out_orientation RAS -i %s -o %s', T1.mgz, T1.nii))
    end
else
    system(sprintf('mri_convert --resample_type nearest --out_orientation RAS -i %s -o %s', T1.mgz, T1.nii))
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% CLASS FILE — convert FreeSurfer ribbon.mgz to mrVista tissue class file
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The ribbon.mgz encodes gray/white/CSF labels; fs_ribbon2itk converts
% it into the NIfTI class format expected by mrVista for 3D mesh generation
fsRibbonFile  = './mri/ribbon.mgz';
outfile       = './nifti/t1_class_raw.nii.gz';
fillWithCSF   = true;   % fill unlabeled voxels with CSF
alignTo       = T1.nii;
resample_type = [];

if exist(outfile, 'file')
    x = input(prompt);
    if x == 1
        delete './nifti/t1_class_raw.nii.gz'
        fs_ribbon2itk(fsRibbonFile, outfile, fillWithCSF, alignTo, resample_type)
    end
else
    fs_ribbon2itk(fsRibbonFile, outfile, fillWithCSF, alignTo, resample_type)
end

% Copy both files into the mrVista anatomy directory
copyfile(T1.nii, anatDir)
copyfile(outfile, anatDir)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% MANUAL SEGMENTATION CORRECTION (itkGray)
% Before continuing:
%   1. Open t1_class_raw.nii.gz in itkGray and correct segmentation errors.
%   2. Save the corrected file as 't1_class.nii.gz' in the anatomy folder.
%   3. Run FreeSurfer surface reconstruction again if the pial/white
%      surfaces need updating (fs_wm_reinstall_longi handles this).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

prompt2 = ['Have you corrected the class file in itkGray AND rerun FreeSurfer?\n' ...
           '(1 = yes, continue  |  2 = no, stop here): '];
x = input(prompt2);
if x == 2
    fprintf(['Please fix the segmentation in itkGray.\n' ...
             'Save output as t1_class.nii.gz, then rerun from this cell.\n'])
    return
end

% Reinstall the corrected segmentation into the FreeSurfer longitudinal
% pipeline and rebuild surfaces
fs_wm_reinstall_longi(anatDir, 't1_class.nii.gz', fsSession, freesurferDir, longiID, baseID, 0)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% mrVista SESSION INITIALIZATION
% Initializes the mrVista session, applies slice-time correction, and
% runs within-scan motion compensation
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd(vistaDir)
sessionPath = pwd;

% Set default GLM parameters (detrending, HRF type)
erParams             = er_defaultParams;
erParams.detrend     = -1;  % linear detrending
erParams.glmHRF      = 3;   % SPM difference-of-gammas HRF

mrAuto_initializeSession(sessionPath, annotations, clipFrames, parfiles, scanGroups, nSlices);
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% BETWEEN-SCAN MOTION COMPENSATION
% Aligns all runs to a reference scan to correct for head movement between
% runs. Results stored in 'MotionComp_RefScan1' data type.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

baseScan = 1;   % run used as the alignment reference
hI = initHiddenInplane('MotionComp', 1);
hI = mrAuto_betweenScanMotComp(hI, 'MotionComp_RefScan1', baseScan, 1:nScans);
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% MEAN MAP AND tSNR MAP
% Computes mean signal and temporal SNR maps — useful for data quality
% checks before proceeding to GLM fitting
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

hI = initHiddenInplane('MotionComp_RefScan1', 1);
hI = computeMeanMap(hI, 0);
hI = computetSNRMap(hI, 0);
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% SCAN GROUPING AND GLM PARAMETER ASSIGNMENT
% Groups scans according to scanGroups and assigns the correct number of
% frames per block (eventsPerBlock) for each group's GLM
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
% Outputs are saved in the mrVista session directory under each GLM name.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for g = 1:nGroups
    clear hI;
    hI = initHiddenInplane('MotionComp_RefScan1', scanGroups{glmOrder(g)}(1));
    erParams = er_getParams(hI, scanGroups{glmOrder(g)}(1), 'MotionComp_RefScan1');
    erParams.annotation    = GLM_names{g};
    erParams.lowPassFilter = 0;   % no low-pass filter (high-pass already applied)
    hI = applyGlm(hI, 'MotionComp_RefScan1', scanGroups{glmOrder(g)}, erParams);
end
mrAuto_computeContrasts(sessionPath, 1:nGroups, active, control, contrastNames);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% INPLANE-TO-VOLUME ALIGNMENT
% Aligns the inplane (functional) anatomy to the 3D volume anatomy (T1).
% This step is interactive — use the mrVista alignment GUI.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

rxAlign;
setVAnatomyPath(fullfile(anatDir, 't1.nii.gz'));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% INSTALL SEGMENTATION AND TRANSFORM TO GRAY MATTER SPACE
% Projects functional data from inplane to the 3D gray matter volume
% defined by the segmentation, and averages time series across voxels
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

convertInplane2Gray(vistaRootDir, subID);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% CONVERT mrVista MAPS TO FreeSurfer SURFACE SPACE
% Projects the estimated parameter maps (betas, contrasts) from mrVista's
% volume space onto the FreeSurfer cortical surface for visualization and
% ROI definition in Freeview / mrMesh
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Build registration .dat file linking mrVista volume to FreeSurfer space
createRegisterDat(fullfile(anatDir, 't1.nii.gz'), freesurferDir, fsSession)

% Project mrVista contrast maps to the FreeSurfer surface
convertMrVParams2FS(freesurferDir, fsSession, vistaRootDir, subID, contrastNames)

% Optionally smooth the projected maps before saving
% (smooth = 1 matches smoothing applied in earlier pipeline stages)
smooth = 1;
mrvParams2fs(fullfile(vistaRootDir, subID), ...
             fullfile(freesurferDir, fsSession), ...
             smooth, contrastNames)

% Done — you can now open the projected maps in Freeview or mrVista mrMesh
% to inspect the data and define functional ROIs (mOTS-words, pOTS-words,
% OTS-limbs)
