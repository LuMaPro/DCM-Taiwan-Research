function cfg = config()
% CONFIG  Paths and parameters of the DCM pipeline (edit here only).

% --- Paths -------------------------------------------------------------
cfg.spm  = 'C:\toolbox\spm12';                                   % SPM12 install
cfg.root = 'C:\Users\Lucas\OneDrive\Área de Trabalho\Sheng-Min Huang';
cfg.data = fullfile(cfg.root, 'noBP');                           % preprocessed fMRI (RABIES)
cfg.rois = fullfile(cfg.root, 'seed');                           % ROI masks (same grid as data)
cfg.out  = fullfile(cfg.root, 'results');                        % outputs (kept out of git)
cfg.work = fullfile(tempdir, 'dcm_work');                        % unzipped .nii (temporary)

% --- Acquisition -------------------------------------------------------
cfg.TR = 2;        % repetition time (s)
cfg.TE = 0.015;    % echo time (s): PLACEHOLDER, typical rodent 7T value, to be confirmed

% --- Hemodynamic and BOLD model (used by estimate_dcm) ---------------------
% Start = SPM12 human defaults (spm_fx_fmri.m / spm_gx_fmri.m, 1.5T), so the
% results must be identical to spm_dcm_fmri_csd. Change one at a time later.

% hemodynamics: neurons -> blood (spm_fx_fmri.m, H vector)
cfg.hemo.decay   = 0.64;   % H(1) signal decay (1/s)
cfg.hemo.autoreg = 0.32;   % H(2) autoregulation (1/s)
cfg.hemo.transit = 2.00;   % H(3) transit time (s)
cfg.hemo.alpha   = 0.32;   % H(4) Grubb's exponent (vessel stiffness)
cfg.hemo.E0      = 0.40;   % H(5) resting oxygen extraction fraction

% BOLD signal: blood -> MRI signal (spm_gx_fmri.m)
cfg.bold.TE  = 0.04;       % echo time (s)            SPM default, NOT cfg.TE yet
cfg.bold.V0  = 4;          % resting venous volume (%)
cfg.bold.r0  = 25;         % intravascular relaxation slope (Hz), field dependent
cfg.bold.nu0 = 40.3;       % frequency offset at vessel surface (Hz), field dependent

% --- Regions of the pilot model ------------------------------------------
% names = file prefixes of the masks (<name>_seed.nii.gz)
cfg.roi_names = {'MO', 'SS', 'TH', 'P', 'CB'};
end
