%% PILOT - STEP 2: specify and estimate the spectral DCM of one run
% Run section by section (Run Section) and check the output of each one.

%% 2.1 Setup: load the time series saved in step 1
cfg = config();
addpath(cfg.spm);
sub = 'm01';  ses = '5';  run = 1;

outdir = fullfile(cfg.out, 'pilot');
tag    = sprintf('sub-%s_ses-%s_run-%02d', sub, ses, run);
load(fullfile(outdir, ['ts_' tag '.mat']), 'Y', 'info');
fprintf('Loaded Y: %d volumes x %d regions (%s)\n', size(Y), strjoin({info.name}, ', '));

dcmfile = ['DCM_' tag cfg.test '.mat'];             % one file per set of values (config.m)
fprintf('Result file of this test: %s\n', dcmfile);

%% 2.2 Specify: build the DCM structure
DCM = specify_dcm(Y, info, cfg);

disp(DCM);                   % fields of the model
disp('A matrix (1 = connection estimated):');
disp(array2table(DCM.a, 'RowNames', strcat('to_', {info.name}), ...
                        'VariableNames', strcat('from_', {info.name})));

%% 2.3 Estimate (spectral DCM) - takes a few minutes
% estimate_dcm = copy of spm_dcm_fmri_csd with the hemodynamic/BOLD
% constants taken from config.m (identical to SPM with the default values).
DCM.name = fullfile(outdir, dcmfile);               % where the result is saved
tic;
DCM = estimate_dcm(DCM, cfg);
fprintf('\nDone in %.1f min. F = %.4f. Saved in:\n%s\n', toc / 60, DCM.F, DCM.name);

%% 2.4 Fit per pair of regions: data (blue dotted) vs model (red)
% Loads the saved result, so it also works without re-running 2.3.
load(fullfile(outdir, dcmfile), 'DCM');
plot_csd_fit(DCM);            % real part
plot_csd_fit(DCM, 'imag');    % imaginary part (phase lag between regions)
