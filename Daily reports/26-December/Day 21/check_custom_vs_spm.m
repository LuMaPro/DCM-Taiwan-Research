%% CHECK: estimate_dcm (custom hemodynamics) vs spm_dcm_fmri_csd (SPM)
% With the SPM default values in config.m, both must give IDENTICAL results.
% Run from the repository root (where config.m is). Takes ~6 min.

%% Setup
if ~exist('config', 'file')                 % running from this Day folder
    addpath(fullfile(pwd, '..', '..', '..'));   % -> repository root
end
cfg = config();
addpath(cfg.spm);
sub = 'm01';  ses = '5';  run = 1;
tag = sprintf('sub-%s_ses-%s_run-%02d', sub, ses, run);

load(fullfile(cfg.out, 'pilot', ['ts_' tag '.mat']), 'Y', 'info');
outdir = fullfile(cfg.out, 'validation');
if ~exist(outdir, 'dir'), mkdir(outdir); end

%% Same model, two estimators
DCM0      = specify_dcm(Y, info, cfg);

DCMs      = DCM0;
DCMs.name = fullfile(outdir, ['DCM_spm_' tag '.mat']);
DCMs      = spm_dcm_fmri_csd(DCMs);              % original SPM

DCMc      = DCM0;
DCMc.name = fullfile(outdir, ['DCM_custom_' tag '.mat']);
DCMc      = estimate_dcm(DCMc, cfg);             % our copy

%% Compare
d = @(a, b) max(abs(full(spm_vec(a)) - full(spm_vec(b))));
fprintf('\n=== custom vs SPM (max absolute difference) ===\n');
fprintf('F  (free energy)      : %g   (SPM %.4f | custom %.4f)\n', abs(DCMs.F - DCMc.F), DCMs.F, DCMc.F);
fprintf('Ep (all parameters)   : %g\n', d(DCMs.Ep, DCMc.Ep));
fprintf('Ep.A (connections)    : %g\n', d(DCMs.Ep.A, DCMc.Ep.A));
fprintf('Cp (posterior cov.)   : %g\n', d(DCMs.Cp, DCMc.Cp));
fprintf('Hc (predicted spectra): %g\n', d(DCMs.Hc, DCMc.Hc));
same = isequal(spm_vec(DCMs.Ep), spm_vec(DCMc.Ep)) && DCMs.F == DCMc.F;
fprintf('Bit-for-bit identical : %d\n', same);
