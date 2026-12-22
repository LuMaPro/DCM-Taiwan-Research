%% PILOT - COMPARE: all tests of the same run, side by side
% Lists every DCM_<run>*.mat already estimated. The free energy F can be
% compared because all tests use the same data. Higher F = better model;
% a difference above 3 is strong evidence.

%% Table of tests
cfg = config();
addpath(cfg.spm);
sub = 'm01';  ses = '5';  run = 1;

outdir = fullfile(cfg.out, 'pilot');
tag    = sprintf('sub-%s_ses-%s_run-%02d', sub, ses, run);
files  = dir(fullfile(outdir, ['DCM_' tag '*.mat']));

n = numel(files);
[F, dF, VarExpl, MaxConn] = deal(zeros(n, 1));
Test = cell(n, 1);
ref  = load(fullfile(outdir, ['DCM_' tag '.mat']), 'DCM');      % human values
for i = 1:n
    S = load(fullfile(outdir, files(i).name), 'DCM');
    assert(isequal(S.DCM.Y.y, ref.DCM.Y.y), 'Different data in %s: F cannot be compared', files(i).name);
    D          = spm_dcm_fmri_check(S.DCM, true);               % true = no figure
    F(i)       = S.DCM.F;
    dF(i)      = S.DCM.F - ref.DCM.F;
    VarExpl(i) = D.diagnostics(1);
    MaxConn(i) = D.diagnostics(2);
    Test{i}    = erase(files(i).name, {['DCM_' tag], '.mat'});
    if isempty(Test{i}), Test{i} = 'human (reference)'; else, Test{i} = Test{i}(2:end); end
end

disp(sortrows(table(Test, F, dF, VarExpl, MaxConn), 'F', 'descend'));
