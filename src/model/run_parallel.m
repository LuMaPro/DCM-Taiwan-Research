function run_parallel(runs, nworkers)
% RUN_PARALLEL  Estimate many runs using several MATLABs at the same time.
%
%   run_parallel(runs, 3)      % runs: struct array with .sub, .ses, .run (as in
%                              % extract_timeseries), .mouse, .name and .file (result)
%
% Opens nworkers MATLABs in the background, without windows. All of them
% read the same list of runs; each takes the next free run until the list
% ends. Each DCM is independent of the others, so the results are the same
% as estimating one by one. No toolbox needed.
%
% To stop: Ctrl+C. The workers finish the run they are doing and close.
% Call it again to continue: results already saved are skipped.
%
% This file has 3 functions: run_parallel (opens the MATLABs and shows the
% progress), worker (what each of them does) and estimate_run (one run).

if nargin == 1, worker(runs); return, end    % call made by the opened MATLABs

runs = runs(~cellfun(@(f) exist(f, 'file') == 2, {runs.file}));     % still to do
n    = numel(runs);
if n == 0, disp('All results already exist.'); return, end
nworkers = min(nworkers, n);

% --- Queue folder: the list of runs, shared by the workers --------------------
queue = tempname;
mkdir(queue);
save(fullfile(queue, 'runs.mat'), 'runs');
stop = onCleanup(@() fclose(fopen(fullfile(queue, 'stop'), 'w')));  % also after Ctrl+C

% --- Start the workers ----------------------------------------------------------
old  = cd(fileparts(which('config')));       % the workers start in this folder
back = onCleanup(@() cd(old));
for w = 1:nworkers
    base = fullfile(queue, sprintf('worker%d', w));
    fid  = fopen([base '.bat'], 'w');
    fprintf(fid, '@"%s" -nojvm -singleCompThread -batch "config(); run_parallel(''%s'')" > "%s.log" 2>&1\r\n', ...
            fullfile(matlabroot, 'bin', 'matlab.exe'), queue, base);
    fprintf(fid, '@type nul > "%s.end"\r\n', base);                 % written even if it crashes
    fclose(fid);
    system(sprintf('start "" /b cmd /c "%s.bat"', base));
end
fprintf('%d runs, %d workers. Queue folder: %s\n', n, nworkers, queue);

% --- Wait and show the progress ---------------------------------------------------
t0 = tic;  last = -1;
while true
    ended    = numel(dir(fullfile(queue, 'worker*.end'))) == nworkers;
    finished = nnz(cellfun(@(f) exist(f, 'file') == 2, {runs.file}));
    failed   = numel(dir(fullfile(queue, '*.error')));
    if finished + failed ~= last
        last = finished + failed;
        fprintf('%3d of %d done, %d failed (%.1f min)\n', finished, n, failed, toc(t0) / 60);
    end
    if ended, break, end
    pause(5);
end
if finished < n
    error('%d runs were not estimated. See the .error and .log files in %s', n - finished, queue);
end
end


function worker(queue)
% WORKER  Work of each MATLAB opened by run_parallel.
% Takes the next free run of the list until there are none left.
cfg = config();
addpath(cfg.spm);
spm('defaults', 'fmri');
load(fullfile(queue, 'runs.mat'), 'runs');

for k = 1:numel(runs)
    if exist(fullfile(queue, 'stop'), 'file'), break, end
    % a run is taken by creating its folder: only one worker can create it
    [~, ~, id] = mkdir(fullfile(queue, sprintf('run%03d', k)));
    if ~isempty(id), continue, end           % already taken by another worker
    try
        estimate_run(cfg, runs(k));
    catch err
        fid = fopen(fullfile(queue, sprintf('run%03d.error', k)), 'w');
        fprintf(fid, '%s', getReport(err, 'extended', 'hyperlinks', 'off'));
        fclose(fid);
    end
end
end


function estimate_run(cfg, r)
% ESTIMATE_RUN  One run from start to end: time series -> DCM -> saved result.
%
% Uses the values of config.m. The result file has Y and info (time series),
% DCM, niter (iterations used) and converged (0 = SPM stopped at its limit of
% 128 iterations before converging).

folder = fileparts(r.file);
if ~exist(folder, 'dir'), mkdir(folder); end

% --- Time series: the images are unzipped in a private folder, deleted after ---
cfg.work  = tempname;
[Y, info] = extract_timeseries(cfg, r.sub, r.ses, r.run);
rmdir(cfg.work, 's');

% --- DCM ------------------------------------------------------------------------
DCM       = specify_dcm(Y, info, cfg);
DCM.name  = [r.file '.tmp'];                 % renamed only when complete
tic;
log       = evalc('DCM = estimate_dcm(DCM, cfg);');
niter     = numel(regexp(log, 'EM:\('));
converged = contains(log, 'convergence');
DCM.name  = r.file;
save([r.file '.tmp'], 'DCM', 'Y', 'info', 'niter', 'converged', '-mat');
movefile([r.file '.tmp'], r.file);
fprintf('%s %s: F = %.4f, %d iterations, converged = %d, %.1f min\n', ...
        r.mouse, r.name, DCM.F, niter, converged, toc / 60);
end
