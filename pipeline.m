%% PIPELINE: spectral DCM of one run, from the images to the effective connectivity
% Click Run to do everything. The regions and the parameters are in config.m.
% With MATLAB in the repository root (this folder).

%% Run to be analysed
sub = 'm01';  ses = '5';  run = 1;
if exist('job', 'var'), sub = job.sub; ses = job.ses; run = job.run; end   % only when called by run_parallel

%% Setup
cfg = config();
addpath(cfg.spm);

tag     = sprintf('sub-%s_ses-%s_run-%02d', sub, ses, run);
tsfile  = fullfile(cfg.outdir, ['ts_' tag '.mat']);
dcmfile = fullfile(cfg.outdir, ['DCM_' tag cfg.test '.mat']);   % one file per set of values (config.m)
fprintf('Regions: %s\nRun: %s\n', strjoin(cfg.roi_names, ', '), tag);

%% Step 1: one time series per region
extract_timeseries(cfg, sub, ses, run, tsfile);

%% Step 2: specify and estimate the DCM (a few minutes)
model_estimation(cfg, tsfile, dcmfile);

%% Step 3: effective connectivity (A, in Hz), probabilities and graph
A = model_output(dcmfile);
