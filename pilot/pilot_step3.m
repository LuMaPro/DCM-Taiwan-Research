%% PILOT - STEP 3: read the result of the DCM (effective connectivity)
% Run section by section (Run Section) and check the output of each one.

%% 3.1 Setup: load the DCM estimated in step 2
cfg = config();
addpath(cfg.spm);
sub = 'm01';  ses = '5';  run = 1;

outdir = fullfile(cfg.out, 'pilot');
tag    = sprintf('sub-%s_ses-%s_run-%02d', sub, ses, run);
dcmfile = ['DCM_' tag cfg.test '.mat'];  % result of the values set in config.m
load(fullfile(outdir, dcmfile), 'DCM');
names  = DCM.Y.name;
fprintf('Loaded %s  (F = %.4f)\n', dcmfile, DCM.F);

%% 3.2 Quality of the fit (SPM diagnostics)
D = spm_dcm_fmri_check(DCM, true);       % true = no figure
q = D.diagnostics;
fprintf('\nVariance explained   : %6.1f %%   (should be > 10 %%)\n', q(1));
fprintf('Largest connection   : %6.2f Hz  (should be > 0.125 Hz)\n', q(2));
fprintf('Effective parameters : %6.1f     (should be >= 1)\n', q(3));

%% 3.3 Matrix A: effective connectivity (Hz)
% Row = TO, column = FROM (SPM convention). Off-diagonal: + excitatory,
% - inhibitory. Diagonal converted to Hz: self-inhibition = -exp(A)/2.
A = full(DCM.Ep.A);
A(logical(eye(numel(names)))) = -exp(diag(A)) / 2;
Pp = full(DCM.Pp.A);

rows = strcat('to_', names);  cols = strcat('from_', names);
disp('Effective connectivity A (Hz):');
disp(array2table(round(A, 2), 'RowNames', rows, 'VariableNames', cols));
disp('Posterior probability Pp (how sure the model is that the connection is not 0):');
disp(array2table(round(Pp, 2), 'RowNames', rows, 'VariableNames', cols));

%% 3.4 Graph of the connections (Pp > 0.95)
plot_dcm_graph(DCM, 0.95);
exportgraphics(gcf, fullfile(outdir, ['graph_' tag cfg.test '.png']), 'Resolution', 150);
fprintf('Figure saved in %s\n', outdir);
