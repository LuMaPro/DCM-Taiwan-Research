function cfg = config()
% CONFIG  Paths and parameters of the DCM pipeline (edit here only).
% Keep MATLAB in the repository root (this folder) when running the scripts.

% --- Code folders: makes src/ and pilot/ visible to MATLAB ------------------
repo = fileparts(mfilename('fullpath'));
addpath(repo, genpath(fullfile(repo, 'src')), fullfile(repo, 'pilot'));

% --- Paths -------------------------------------------------------------
cfg.spm  = 'C:\toolbox\spm12';                                   % SPM12 install
cfg.root = 'C:\Users\Lucas\OneDrive\Área de Trabalho\Sheng-Min Huang';
cfg.data = fullfile(cfg.root, 'noBP');                           % preprocessed fMRI (RABIES)
cfg.rois = fullfile(cfg.root, 'seed');                           % ROI masks (same grid as data)
cfg.out  = fullfile(cfg.root, 'results');                        % outputs (kept out of git)
cfg.work = fullfile(tempdir, 'dcm_work');                        % unzipped .nii (temporary)

% --- Acquisition -------------------------------------------------------
cfg.TR = 2;        % repetition time (s)
B0     = 7.4;      % scanner field (T)

% --- Hemodynamic and BOLD model (used by estimate_dcm) ---------------------
% _human = SPM12 defaults (spm_fx_fmri.m / spm_gx_fmri.m, 1.5T)
% _mouse = proposed values for this project
% With everything in _human, results must be identical to spm_dcm_fmri_csd.

% 1) Field and echo time (change together)
nu0_human = 40.3;    nu0_mouse = 28.265 * B0;   % frequency offset at vessel surface (Hz)   [Heinzle 2016]
TE_human  = 0.04;    TE_mouse  = 0.015;         % echo time (s)   PLACEHOLDER, to be confirmed

% 2) Signal from inside the vessels (change together)
eps_human = 1;       eps_mouse = 0.09;          % intra/extravascular signal ratio   [Heinzle 2016, calculated for TE 15 ms: redo if TE changes]
r0_human  = 25;      r0_mouse  = 340;           % intravascular relaxation slope (Hz)   [Heinzle 2016: human, 7T]

% 3) Speed of the hemodynamic response (change together)
%    k times faster, same shape: transit / k, decay * k, autoreg * k^2
k = 2;                                          % HYPOTHESIS, based on You 2021 (mouse, same anesthetics)
transit_human = 2.00;    transit_mouse = transit_human / k;     % transit time (s)
decay_human   = 0.64;    decay_mouse   = decay_human * k;       % signal decay (1/s)
autoreg_human = 0.32;    autoreg_mouse = autoreg_human * k^2;   % autoregulation (1/s^2)

% >>> VALUES USED: change by hand (_human or _mouse) <<<
cfg.bold.nu0     = nu0_mouse;
cfg.bold.TE      = TE_mouse;

cfg.bold.epsilon = eps_human;
cfg.bold.r0      = r0_human;

cfg.hemo.transit = transit_human;
cfg.hemo.decay   = decay_human;
cfg.hemo.autoreg = autoreg_human;

% Kept at the SPM value (no reliable mouse value found)
cfg.hemo.E0      = 0.40;   % resting oxygen extraction fraction
cfg.hemo.alpha   = 0.32;   % Grubb's exponent (vessel stiffness)
cfg.bold.V0      = 4;      % resting venous volume (%)

% Name of this test: lists the values that differ from human, so each test has
% its own result file. All human: '' ; otherwise e.g. '_nu0-209_TE-0.015'
used = {'nu0',     cfg.bold.nu0,     nu0_human
        'TE',      cfg.bold.TE,      TE_human
        'eps',     cfg.bold.epsilon, eps_human
        'r0',      cfg.bold.r0,      r0_human
        'transit', cfg.hemo.transit, transit_human
        'decay',   cfg.hemo.decay,   decay_human
        'autoreg', cfg.hemo.autoreg, autoreg_human};
cfg.test = '';
for i = 1:size(used, 1)
    if used{i, 2} ~= used{i, 3}
        cfg.test = sprintf('%s_%s-%.3g', cfg.test, used{i, 1:2});
    end
end

% --- Regions of the pilot model ------------------------------------------
% names = file prefixes of the masks (<name>_seed.nii.gz)
cfg.roi_names = {'MO', 'SS', 'TH', 'P', 'CB'};
end
