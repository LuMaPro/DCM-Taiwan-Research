function cfg = config()
% CONFIG  Paths and parameters of the DCM pipeline (edit here only).
% Keep MATLAB in the repository root (this folder) when running the scripts.

% --- Code folders: makes src/ visible to MATLAB -----------------------------
repo = fileparts(mfilename('fullpath'));
addpath(repo, genpath(fullfile(repo, 'src')));

% --- Paths -------------------------------------------------------------
cfg.spm  = 'C:\toolbox\spm12';                                   % SPM12 install
cfg.root = 'C:\Users\Lucas\OneDrive\Área de Trabalho\Sheng-Min Huang';
cfg.data = fullfile(cfg.root, 'noBP');                           % preprocessed fMRI (RABIES)
cfg.rois = fullfile(cfg.root, 'seed');                           % ROI masks (same grid as data)
cfg.out  = fullfile(cfg.root, 'results');                        % outputs (kept out of git)
cfg.work = fullfile(tempdir, 'dcm_work');                        % unzipped .nii (temporary)

% --- Acquisition -------------------------------------------------------
cfg.TR = 2;        % repetition time (s)
B0     = 9.4;      % scanner field (T)

% --- Hemodynamic and BOLD model (used by estimate_dcm) ---------------------
% _human = SPM12 defaults (spm_fx_fmri.m / spm_gx_fmri.m, 1.5T)
% _mouse = candidate values for our data (mouse, 9.4T), with the source in [ ]
% With everything in _human, results must be identical to spm_dcm_fmri_csd.

% 1) Field and echo time (change together)
nu0_human = 40.3;    nu0_mouse = 28.265 * B0;   % frequency offset at vessel surface (Hz)   [formula: Heinzle 2016, p. 568]
TE_human  = 0.04;    TE_mouse  = 0.014;         % echo time (s)   [our scans, provided by Bruce]

% 2) Signal from inside the vessels: NO explicit value for 9.4T, keep _human
eps_human = 1;       eps_mouse = 0.09;          % intra/extravascular signal ratio   [our calculation from 7T ranges, TE 15 ms]
r0_human  = 25;      r0_mouse  = 340;           % intravascular relaxation slope (Hz)   [Heinzle 2016, p. 568: human, 7T]

% 3) Hemodynamic response (change all five together)
%    explicit mouse values, fitted for a mouse DCM  [Benozzo 2024, p. 3: 7T, halothane; symbols: Friston 2003, Table 1]
transit_human = 2.00;    transit_mouse = 2.75;  % transit time (s)
decay_human   = 0.64;    decay_mouse   = 0.37;  % signal decay (1/s)
autoreg_human = 0.32;    autoreg_mouse = 0.20;  % autoregulation (1/s^2)
E0_human      = 0.40;    E0_mouse      = 0.51;  % resting oxygen extraction fraction
alpha_human   = 0.32;    alpha_mouse   = 0.50;  % Grubb's exponent (vessel stiffness)

% >>> VALUES USED: change by hand (_human or _mouse) <<<
cfg.bold.nu0     = nu0_human;
cfg.bold.TE      = TE_human;

cfg.bold.epsilon = eps_human;
cfg.bold.r0      = r0_human;

cfg.hemo.transit = transit_human;
cfg.hemo.decay   = decay_human;
cfg.hemo.autoreg = autoreg_human;
cfg.hemo.E0      = E0_human;
cfg.hemo.alpha   = alpha_human;

cfg.bold.V0      = 4;      % resting venous volume (%), kept at the SPM value

% Name of this test: lists the values that differ from human, so each test has
% its own result file. All human: '' ; otherwise e.g. '_nu0-266_TE-0.014'
used = {'nu0',     cfg.bold.nu0,     nu0_human
        'TE',      cfg.bold.TE,      TE_human
        'eps',     cfg.bold.epsilon, eps_human
        'r0',      cfg.bold.r0,      r0_human
        'transit', cfg.hemo.transit, transit_human
        'decay',   cfg.hemo.decay,   decay_human
        'autoreg', cfg.hemo.autoreg, autoreg_human
        'E0',      cfg.hemo.E0,      E0_human
        'alpha',   cfg.hemo.alpha,   alpha_human};
cfg.test = '';
for i = 1:size(used, 1)
    if used{i, 2} ~= used{i, 3}
        cfg.test = sprintf('%s_%s-%.3g', cfg.test, used{i, 1:2});
    end
end

% --- Regions of the model ------------------------------------------------
% names = file prefixes of the masks (<name>_seed.nii.gz)
sets.pilot = {'MO', 'SS', 'TH', 'P', 'CB'};
sets.DMN   = {'mPFC', 'ACA', 'OFC', 'RSP'};      % default mode network
sets.Other = {'NTS', 'HY', 'Amyg', 'INS', 'ACA'};

% >>> SET USED: change by hand (pilot, DMN or Other) <<<
roi_set = 'DMN';

cfg.roi_names = sets.(roi_set);
cfg.outdir    = fullfile(cfg.out, roi_set);  % each set has its own results folder

% --- Time series of each region -------------------------------------------
% true = first eigenvariate of the voxels (as SPM); false = simple mean of the voxels
cfg.eigenvariate = true;
if ~cfg.eigenvariate, cfg.outdir = [cfg.outdir '_mean']; end   % separate results folder
end
