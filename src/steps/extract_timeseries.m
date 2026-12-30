function [Y, info] = extract_timeseries(cfg, sub, ses, run, tsfile)
% EXTRACT_TIMESERIES  Step 1: one time series per ROI for one fMRI run.
%
%   [Y, info] = extract_timeseries(cfg, 'm01', '5', 1)           % only calculates
%   [Y, info] = extract_timeseries(cfg, 'm01', '5', 1, tsfile)   % also shows and saves
%
%   Y    : T x R matrix (T volumes, R regions), one column per ROI
%   info : region names, number of voxels, variance explained, centre (mm)
%
% Each region is summarised by the first eigenvariate or by the mean of its
% voxels (cfg.eigenvariate, in config.m).

% --- 1. Find and unzip the run (SPM cannot read .nii.gz) ----------------
pat = sprintf('*sub-%s_ses-%s_task-rest_run-%02d_bold', sub, ses, run);
f   = dir(fullfile(cfg.data, pat, '*.nii.gz'));
assert(numel(f) == 1, 'Run not found (or not unique): %s', pat);
nii = unzip_nii(fullfile(f.folder, f.name), cfg.work);

% --- 2. Read the 4D data: voxels x time ----------------------------------
V    = spm_vol(nii);
D    = spm_read_vols(V);                 % X x Y x Z x T
T    = size(D, 4);
D    = reshape(D, [], T);                % (voxels) x T

% --- 3. One time series per ROI -----------------------------------------
R    = numel(cfg.roi_names);
Y    = zeros(T, R);
info = struct('name', cfg.roi_names, 'nvox', 0, 'var_expl', 0, 'xyz', []);

for r = 1:R
    mfile = unzip_nii(fullfile(cfg.rois, [cfg.roi_names{r} '_seed.nii.gz']), cfg.work);
    M     = spm_vol(mfile);
    assert(isequal(M.dim, V(1).dim) && norm(M.mat - V(1).mat) < 1e-3, ...
           'Mask %s is not on the same grid as the data', cfg.roi_names{r});
    mask  = spm_read_vols(M) > 0;

    y = D(mask(:), :)';                  % T x (voxels in the ROI)
    y = y(:, std(y) > 0);                % drop empty voxels (outside brain)
    y = y - mean(y);                     % remove the constant (mean)

    if cfg.eigenvariate
        [Y(:, r), info(r).var_expl] = first_eigenvariate(y);
    else
        Y(:, r) = mean(y, 2);
        info(r).var_expl = NaN;
    end
    info(r).nvox = size(y, 2);

    [i, j, k]   = ind2sub(M.dim, find(mask));
    xyz         = M.mat * [i j k ones(numel(i), 1)]';
    info(r).xyz = mean(xyz(1:3, :), 2)'; % ROI centre in mm
end
info(1).file = f.name;

if nargin < 5, return, end

% --- 4. Show ---------------------------------------------------------------
fprintf('\nFile: %s\n', info(1).file);
fprintf('Y: %d volumes x %d regions\n\n', size(Y));
disp(struct2table(rmfield(info, 'file')));
plot_timeseries(Y, cfg);

% --- 5. Save ---------------------------------------------------------------
if ~exist(fileparts(tsfile), 'dir'), mkdir(fileparts(tsfile)); end
save(tsfile, 'Y', 'info', 'cfg');
fprintf('Saved in %s\n', tsfile);
end


function plot_timeseries(Y, cfg)
% Time series of the regions and the correlation between them.
R = size(Y, 2);
figure('Name', 'Step 1: time series', 'Color', 'w', 'Position', [100 100 1100 450]);

subplot(1, 2, 1);
t = (0:size(Y, 1) - 1) * cfg.TR;
plot(t, Y + 3 * (0:R - 1));              % one line per region, stacked
yticks(3 * (0:R - 1)); yticklabels(cfg.roi_names);
xlabel('time (s)'); title('ROI time series'); axis tight;

subplot(1, 2, 2);
imagesc(corrcoef(Y), [-1 1]); colorbar; axis square;
xticks(1:R); xticklabels(cfg.roi_names);
yticks(1:R); yticklabels(cfg.roi_names);
title('Correlation (functional connectivity)');
end


function [u, pct] = first_eigenvariate(y)
% Same computation as spm_regions.m (SPM VOI extraction).
[~, s, v] = svd(y' * y);
s   = diag(s);
v   = v(:, 1);
u   = y * v / sqrt(s(1));
d   = sign(sum(v));                      % sign so it follows the mean signal
u   = u * d * sqrt(s(1) / size(y, 2));
pct = 100 * s(1) / sum(s);               % % of the ROI variance it explains
end


function out = unzip_nii(gz, work)
% Unzip a .nii.gz into the work folder once (reuse it afterwards).
[~, name] = fileparts(gz);               % name = 'xxx.nii'
out = fullfile(work, name);
if ~exist(out, 'file')
    if ~exist(work, 'dir'), mkdir(work); end
    gunzip(gz, work);
end
end
