function run_parallel(nworkers, imgdir, only)
% RUN_PARALLEL  Run pipeline.m for all runs, using several MATLABs at the same time.
%
%   config();                                                           % once, to find this file
%   run_parallel(3, 'Daily reports/26-December/Day 29/DMN2/img')        % all mice, all runs
%   run_parallel(3, 'Daily reports/26-December/Day 29/DMN2/img', 'm01') % only one mouse
%
%   nworkers : how many MATLABs work at once (3 is the limit for 8 GB of memory)
%   imgdir   : where the matrices are saved, inside the repository:
%              <imgdir>/mouse01/functional/sess5_run1.png  (correlation, r)
%              <imgdir>/mouse01/effective/sess5_run1.png   (A, in Hz)
%   only     : (optional) use only the folders with this text in the name
%
% The regions and the parameters are the ones in config.m. The .mat results
% and the graphs go to the results folder, as when pipeline.m is run by hand.
%
% To stop: Ctrl+C. The workers finish the run they are doing and close.
% Call it again to continue: what is already saved is skipped.
%
% This file has 4 functions: run_parallel (opens the MATLABs and shows the
% progress), list_runs, worker (what each of them does) and one_run.

if nargin == 1, worker(nworkers); return, end    % call made by the opened MATLABs
if nargin < 3, only = ''; end

cfg  = config();
repo = fileparts(which('config'));
runs = list_runs(cfg, fullfile(repo, imgdir), only);
runs = runs(~cellfun(@(f) exist(f, 'file') == 2, {runs.effective}));     % still to do
n    = numel(runs);
if n == 0, disp('All results already exist.'); return, end
nworkers = min(nworkers, n);

% --- Queue folder: the list of runs, shared by the workers --------------------
queue = tempname;
mkdir(queue);
save(fullfile(queue, 'runs.mat'), 'runs');
stop = onCleanup(@() fclose(fopen(fullfile(queue, 'stop'), 'w')));  % also after Ctrl+C

% --- Start the workers ----------------------------------------------------------
% Each worker has its own temporary folder, so that two of them never unzip
% the same file at the same time.
old  = cd(repo);                             % the workers start in this folder
back = onCleanup(@() cd(old));
for w = 1:nworkers
    base = fullfile(queue, sprintf('worker%d', w));
    mkdir(base);
    fid  = fopen([base '.bat'], 'w');
    fprintf(fid, '@set "TEMP=%s"\r\n@set "TMP=%s"\r\n', base, base);
    fprintf(fid, '@"%s" -singleCompThread -batch "config(); run_parallel(''%s'')" > "%s.log" 2>&1\r\n', ...
            fullfile(matlabroot, 'bin', 'matlab.exe'), queue, base);
    fprintf(fid, '@type nul > "%s.end"\r\n', base);                 % written even if it crashes
    fclose(fid);
    system(sprintf('start "" /b cmd /c "%s.bat"', base));
end
fprintf('Regions: %s\n', strjoin(cfg.roi_names, ', '));
fprintf('%d runs, %d workers. Queue folder: %s\n', n, nworkers, queue);

% --- Wait and show the progress ---------------------------------------------------
t0 = tic;  last = -1;
while true
    ended    = numel(dir(fullfile(queue, 'worker*.end'))) == nworkers;
    finished = nnz(cellfun(@(f) exist(f, 'file') == 2, {runs.effective}));
    failed   = numel(dir(fullfile(queue, '*.error')));
    if finished + failed ~= last
        last = finished + failed;
        fprintf('%3d of %d done, %d failed (%.1f min)\n', finished, n, failed, toc(t0) / 60);
    end
    if ended || finished + failed == n, break, end
    pause(5);
end
if finished < n
    error('%d runs were not finished. See the .error and .log files in %s', n - finished, queue);
end
end


function runs = list_runs(cfg, imgdir, only)
% LIST_RUNS  Every fMRI run found in cfg.data, ordered by mouse, session, run.
% The sessions are read from the folder names because each mouse has its own
% session numbers (m01: 5, 12, 20 ...; m02: 6, 13, 21 ...).
%
%   .sub, .ses, .run        : as in pipeline.m ('m01', '5', 1)
%   .ts, .dcm               : results saved by pipeline.m
%   .functional, .effective : images of the matrices

d   = dir(fullfile(cfg.data, '*_bold'));
d   = d(contains({d.name}, only));                       % '' = all of them
tok = regexp({d.name}, 'sub-(m\d+)_ses-(\d+)_task-rest_run-(\d+)_bold', 'tokens', 'once');
tok = vertcat(tok{:});                                   % one line per run: sub, ses, run
assert(~isempty(tok), 'No runs found in %s', cfg.data);
num = [cellfun(@(s) str2double(s(2:end)), tok(:, 1)), str2double(tok(:, 2:3))];
[num, order] = sortrows(num);
tok = tok(order, :);

for k = 1:size(num, 1)
    tag    = sprintf('sub-%s_ses-%s_run-%02d', tok{k, 1:2}, num(k, 3));
    folder = fullfile(imgdir, sprintf('mouse%02d', num(k, 1)));
    png    = sprintf('sess%d_run%d%s.png', num(k, 2:3), cfg.test);
    runs(k) = struct('sub', tok{k, 1}, 'ses', tok{k, 2}, 'run', num(k, 3), ...
                     'name', sprintf('mouse%02d  sess%d run%d', num(k, :)), ...
                     'ts',  fullfile(cfg.outdir, ['ts_' tag '.mat']), ...
                     'dcm', fullfile(cfg.outdir, ['DCM_' tag cfg.test '.mat']), ...
                     'functional', fullfile(folder, 'functional', png), ...
                     'effective',  fullfile(folder, 'effective',  png)); %#ok<AGROW>
end
end


function worker(queue)
% WORKER  Work of each MATLAB opened by run_parallel.
% Takes the next free run of the list until there are none left.
cfg = config();
addpath(cfg.spm);
spm('defaults', 'fmri');
set(groot, 'DefaultFigureVisible', 'off');   % the figures of pipeline.m stay hidden
spm_get_defaults('cmdline', true);           % SPM does not open its own windows
assert(startsWith(cfg.work, queue), 'The worker is not using its own temporary folder');
load(fullfile(queue, 'runs.mat'), 'runs');

for k = 1:numel(runs)
    if exist(fullfile(queue, 'stop'), 'file'), break, end
    % a run is taken by creating its folder: only one worker can create it
    [~, ~, id] = mkdir(fullfile(queue, sprintf('run%03d', k)));
    if ~isempty(id), continue, end           % already taken by another worker
    try
        one_run(runs(k));
    catch err
        fid = fopen(fullfile(queue, sprintf('run%03d.error', k)), 'w');
        fprintf(fid, '%s', getReport(err, 'extended', 'hyperlinks', 'off'));
        fclose(fid);
    end
    close all
    if exist(cfg.work, 'dir'), rmdir(cfg.work, 's'); end    % unzipped images of this run
end
end


function one_run(job)
% ONE_RUN  pipeline.m for one run, then the images of its two matrices.
if ~exist(job.dcm, 'file')
    pipeline                                 % reads sub, ses and run from "job"
end

S     = load(job.ts, 'Y');
R     = load(job.dcm, 'DCM');
names = R.DCM.Y.name;
A     = full(R.DCM.Ep.A);
d     = logical(eye(numel(names)));
A(d)  = -exp(A(d)) / 2;                      % self-inhibition in Hz (SPM convention)

for f = {job.functional, job.effective}
    if ~exist(fileparts(f{1}), 'dir'), mkdir(fileparts(f{1})); end
end
plot_matrix(corrcoef(S.Y), names, job.name, 'functional', job.functional);
plot_matrix(A,             names, job.name, 'effective',  job.effective);
end
