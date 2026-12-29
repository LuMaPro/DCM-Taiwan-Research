function tests = test_human_example
% TEST_HUMAN_EXAMPLE  Our pipeline vs the SPM12 toolbox, on SPM's own human example.
%
%   runtests('tests')      % with MATLAB in the repository root
%
% Example: spectral DCM tutorial of the SPM12 manual, chapter 38 (one human
% subject at rest, default mode network: PCC, mPFC, LIPC, RIPC).
% It runs on GitHub at every push (.github/workflows/tests.yml).
%
% Files in tests/human_example, all saved by the SPM interface (by hand):
%   VOI_*_1.mat : time series of the 4 regions (input of the test)
%   DCM_DMN.mat : DCM estimated in the interface (expected result)
%
% The parameters are fixed here, so the test does not depend on the values
% chosen in config.m. It covers steps 2 and 3 of pipeline.m; step 1 (time
% series from the images) is not tested, because the images are not in git.
tests = functiontests(localfunctions);
end

function setupOnce(t)
% Steps 2 and 3 of pipeline.m, only once for all the tests below
here = fileparts(mfilename('fullpath'));
addpath(fileparts(here));                             % repository root
cfg  = config();
addpath(cfg.spm);
spm('defaults', 'fmri');
spm_get_defaults('cmdline', true);                    % SPM does not open windows
t.TestData.visible = get(groot, 'DefaultFigureVisible');
set(groot, 'DefaultFigureVisible', 'off');
t.TestData.tmp = tempname;                            % deleted at the end
mkdir(t.TestData.tmp);

% SPM12 default values, as in the interface
cfg.TR   = 2;
cfg.bold = struct('nu0', 40.3, 'TE', 0.04, 'epsilon', 1, 'r0', 25, 'V0', 4);
cfg.hemo = struct('transit', 2, 'decay', 0.64, 'autoreg', 0.32, 'E0', 0.4, 'alpha', 0.32);

% Time series extracted in the interface, in the format of extract_timeseries
data  = fullfile(here, 'human_example');
names = {'PCC', 'mPFC', 'LIPC', 'RIPC'};
for r = 1:4
    V       = load(fullfile(data, ['VOI_' names{r} '_1.mat']), 'xY');
    Y(:, r) = V.xY.u;                                                     %#ok<AGROW>
    info(r) = struct('name', names{r}, 'xyz', V.xY.xyz');                 %#ok<AGROW>
end
tsfile  = fullfile(t.TestData.tmp, 'ts_example.mat');
dcmfile = fullfile(t.TestData.tmp, 'DCM_example.mat');
save(tsfile, 'Y', 'info');

t.TestData.ours    = model_estimation(cfg, tsfile, dcmfile);              % step 2
t.TestData.A_Hz    = model_output(dcmfile);                               % step 3
S                  = load(fullfile(data, 'DCM_DMN.mat'), 'DCM');
t.TestData.toolbox = S.DCM;

% Largest difference accepted. Only rounding: the same code gives differences
% of up to 1e-8 when the processor does the calculations in another order.
t.TestData.eps = 1e-6;
end

function teardownOnce(t)
close all
set(groot, 'DefaultFigureVisible', t.TestData.visible);
rmdir(t.TestData.tmp, 's');
end

% --- Tests: values obtained by hand in the SPM12 toolbox ---------------------------

function test_free_energy(t)
verifyEqual(t, t.TestData.ours.F, -319.508996751152, 'AbsTol', t.TestData.eps);
end

function test_quality_of_the_fit(t)
%          variance explained (%)  largest connection (Hz)  effective parameters
toolbox = [89.192878609            0.559288199              106.463122772];
D       = spm_dcm_fmri_check(t.TestData.ours, true);
verifyEqual(t, D.diagnostics(1:3), toolbox, 'AbsTol', t.TestData.eps);
end

function test_connections(t)
% A as in the interface (row = TO, column = FROM; the diagonal is not in Hz)
%           PCC                 mPFC                LIPC                RIPC
toolbox = [ 0.694268851523837   0.176494201176686   0.529687825279829  -0.291183290676354    % PCC
           -0.129487182862349   0.599254862928934   0.559288198530478  -0.091974242917970    % mPFC
           -0.272187102150883   0.050743605982508  -0.301821197174511   0.463663677178338    % LIPC
            0.236831153412906  -0.087386924314114   0.142727496196717   0.463699412003194];  % RIPC
verifyEqual(t, full(t.TestData.ours.Ep.A), toolbox, 'AbsTol', t.TestData.eps);

% model_output: same values, with the diagonal in Hz (-exp(A) / 2)
d          = logical(eye(4));
toolbox(d) = -exp(toolbox(d)) / 2;
verifyEqual(t, t.TestData.A_Hz, toolbox, 'AbsTol', t.TestData.eps);
end

function test_probabilities(t)
% Pp: probability of each connection
%           PCC                 mPFC                LIPC                RIPC
toolbox = [ 1.000000000000000   0.974457982859588   0.999999999999985   0.999552539789346    % PCC
            0.933801084247166   0.999999999999993   0.999999999999998   0.863223804736886    % mPFC
            0.999994673570668   0.772169302771701   0.998801630710568   0.999999999994784    % LIPC
            0.998777098002058   0.893299796105911   0.978574203460927   0.999999999799437];  % RIPC
verifyEqual(t, full(t.TestData.ours.Pp.A), toolbox, 'AbsTol', t.TestData.eps);
end

function test_other_outputs(t)
% The other results, compared with the file saved by the interface
out = {'Hc',  'Predicted spectra (BOLD)'
       'Rc',  'Residuals'
       'dtf', 'Transfer functions'
       'coh', 'Coherence'
       'fsd', 'Phase delay'};
for i = 1:size(out, 1)
    verifyEqual(t, t.TestData.ours.(out{i, 1}), t.TestData.toolbox.(out{i, 1}), ...
                'AbsTol', t.TestData.eps, out{i, 2});
end
end
