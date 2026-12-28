function DCM = model_estimation(cfg, tsfile, dcmfile)
% MODEL_ESTIMATION  Step 2: specify and estimate the spectral DCM of one run.
%
%   DCM = model_estimation(cfg, tsfile, dcmfile)
%
%   tsfile  : time series saved by extract_timeseries (step 1)
%   dcmfile : where the estimated DCM is saved
%
% estimate_dcm = copy of spm_dcm_fmri_csd with the hemodynamic/BOLD constants
% taken from config.m (identical to SPM with the default values).

% --- 1. Specify: build the DCM structure ------------------------------------
load(tsfile, 'Y', 'info');
DCM   = specify_dcm(Y, info, cfg);
names = {info.name};

disp(DCM);                   % fields of the model
disp('A matrix (1 = connection estimated):');
disp(array2table(DCM.a, 'RowNames', strcat('to_', names), 'VariableNames', strcat('from_', names)));

% --- 2. Estimate: takes a few minutes ----------------------------------------
DCM.name = dcmfile;          % estimate_dcm saves the result here
tic;
DCM = estimate_dcm(DCM, cfg);
fprintf('\nDone in %.1f min. F = %.4f. Saved in:\n%s\n', toc / 60, DCM.F, DCM.name);

% --- 3. Fit per pair of regions: data (blue dotted) vs model (red) ------------
plot_csd_fit(DCM);            % real part
plot_csd_fit(DCM, 'imag');    % imaginary part (phase lag between regions)
end
