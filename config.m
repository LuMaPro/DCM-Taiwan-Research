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

% --- Regions of the pilot model ------------------------------------------
% names = file prefixes of the masks (<name>_seed.nii.gz)
cfg.roi_names = {'MO', 'SS', 'TH', 'P', 'CB'};
end
