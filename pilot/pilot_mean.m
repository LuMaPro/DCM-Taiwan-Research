%% PILOT - MEAN: one mean effective connectivity matrix for each mouse
% 1 mouse -> 14 runs -> 14 matrices -> 1 mean matrix, with the SPM default values.
% Run section by section. Section 2 is the long one; it can be stopped and
% continued later (results already saved are skipped).

%% 1 Setup
cfg = config();
addpath(cfg.spm);
assert(isempty(cfg.test), 'config.m is not at the SPM default values: %s', cfg.test);

outdir = fullfile(cfg.out, 'mean_default');              % .mat results (out of git)
imgdir = fullfile(fileparts(which('config')), 'Daily reports', '26-December', 'Day 23', 'img');

runs = list_runs(cfg);                                   % every run found in cfg.data
for k = 1:numel(runs)
    runs(k).file = fullfile(outdir, runs(k).mouse, ['DCM_' runs(k).name '.mat']);
end
mice = unique({runs.mouse});
for m = 1:numel(mice)
    fprintf('%s: %d runs\n', mice{m}, nnz(strcmp({runs.mouse}, mice{m})));
end

%% 2 Estimate all runs, several at the same time
% nworkers = how many MATLABs work at once (3 is the limit for 8 GB of memory;
% close other programs first, or use 2).
nworkers = 3;
run_parallel(runs, nworkers);

%% 3 Images: the matrix of each run, and the mean matrix of each mouse
for m = 1:numel(mice)
    R      = runs(strcmp({runs.mouse}, mice{m}));
    folder = fullfile(imgdir, mice{m});
    if ~exist(fullfile(folder, 'matrices'), 'dir'), mkdir(fullfile(folder, 'matrices')); end

    A = [];  F = zeros(numel(R), 1);  VarExpl = F;  Converged = F;
    for k = 1:numel(R)
        S = load(R(k).file, 'DCM', 'converged');
        [A(:, :, k), names] = connectivity(S.DCM); %#ok<SAGROW>
        D = spm_dcm_fmri_check(S.DCM, true);             % true = no figure
        F(k) = S.DCM.F;  VarExpl(k) = D.diagnostics(1);  Converged(k) = S.converged;
        plot_matrix(A(:, :, k), names, sprintf('%s  %s', mice{m}, strrep(R(k).name, '_', ' ')), ...
                    fullfile(folder, 'matrices', [R(k).name '.png']));
    end

    % simple mean: every run has the same weight
    Amean = mean(A, 3);
    Asd   = std(A, 0, 3);
    plot_matrix(Amean, names, sprintf('%s  mean of %d runs (+/- SD)', mice{m}, numel(R)), ...
                fullfile(folder, 'mean.png'), Asd);
    run_names = {R.name};
    save(fullfile(outdir, mice{m}, 'mean.mat'), 'A', 'Amean', 'Asd', 'names', 'run_names');

    fprintf('\n%s\n', mice{m});
    disp(table(run_names', F, VarExpl, Converged, 'VariableNames', {'Run', 'F', 'VarExpl', 'Converged'}));
end


%% Functions used above
function runs = list_runs(cfg)
% LIST_RUNS  Every fMRI run found in cfg.data, ordered by mouse, session, run.
%
%   runs(k).sub, .ses, .run : as in extract_timeseries ('m01', '5', 1)
%   runs(k).mouse, .name    : names for folders and files ('mouse01', 'sess5_run1')
%
% The sessions are read from the folder names because each mouse has its own
% session numbers (m01: 5, 12, 20 ...; m02: 6, 13, 21 ...).

d   = dir(fullfile(cfg.data, '*_bold'));
tok = regexp({d.name}, 'sub-(m\d+)_ses-(\d+)_task-rest_run-(\d+)_bold', 'tokens', 'once');
tok = vertcat(tok{:});                                   % one line per run: sub, ses, run

num = [cellfun(@(s) str2double(s(2:end)), tok(:, 1)), str2double(tok(:, 2:3))];
[num, order] = sortrows(num);
tok = tok(order, :);

for k = 1:size(num, 1)
    runs(k) = struct('sub', tok{k, 1}, 'ses', tok{k, 2}, 'run', num(k, 3), ...
                     'mouse', sprintf('mouse%02d', num(k, 1)), ...
                     'name', sprintf('sess%d_run%d', num(k, 2:3))); %#ok<AGROW>
end
end

function [A, names] = connectivity(DCM)
% CONNECTIVITY  Effective connectivity in Hz (row = TO, column = FROM).
% The diagonal is converted to Hz: self-inhibition = -exp(A)/2 (SPM convention).
A     = full(DCM.Ep.A);
names = DCM.Y.name;
d     = logical(eye(numel(names)));
A(d)  = -exp(A(d)) / 2;
end

function plot_matrix(A, names, name, file, SD)
% PLOT_MATRIX  Save an effective connectivity matrix as an image.
%
%   plot_matrix(A, names, 'mouse01  sess5 run1', 'sess5_run1.png')
%   plot_matrix(Amean, names, 'mouse01  mean', 'mean.png', SD)   % also writes +/- SD
%
% Row = TO, column = FROM. Red = excitatory (+), blue = inhibitory (-).
% Same colour scale (-1 to 1 Hz) in every image.
n   = numel(names);
g   = linspace(0, 1, 128)';
mid = [0.94 0.94 0.94];  blue = [0.12 0.35 0.75];  red = [0.80 0.15 0.15];

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 620 540]);
try, theme(fig, 'light'); end %#ok<TRYNC>
imagesc(A, [-1 1]);  axis square;
colormap([blue + (mid - blue) .* g; mid + (red - mid) .* g]);
cb = colorbar;  cb.Label.String = 'Hz';
xticks(1:n); xticklabels(names); xlabel('from');
yticks(1:n); yticklabels(names); ylabel('to');
for i = 1:n
    for j = 1:n
        txt = sprintf('%.2f', A(i, j));
        if nargin > 4, txt = sprintf('%s\n\\fontsize{8}\\pm%.2f', txt, SD(i, j)); end
        col = [0.1 0.1 0.1]; if abs(A(i, j)) > 0.6, col = [1 1 1]; end
        text(j, i, txt, 'Color', col, 'HorizontalAlignment', 'center', 'FontSize', 11);
    end
end
title(name);
exportgraphics(fig, file, 'Resolution', 100);
close(fig);
end
