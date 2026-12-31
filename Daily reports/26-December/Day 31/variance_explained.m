%% Variance of each ROI explained by one signal: first eigenvariate vs simple mean
% The ROIs are the ones in config.m.
sub = 'm01';  ses = '5';  run = 1;

addpath(fullfile(fileparts(mfilename('fullpath')), '../../..'));   % to find config.m
cfg = config();
addpath(cfg.spm);
read_nii = @(file) spm_read_vols(spm_vol(char(gunzip(file, cfg.work))));

f = dir(fullfile(cfg.data, sprintf('*sub-%s_ses-%s_*_run-%02d_bold', sub, ses, run), '*.nii.gz'));
D = read_nii(fullfile(f.folder, f.name));
D = reshape(D, [], size(D, 4));                       % voxels x time

for roi = cfg.roi_names
    mask = read_nii(fullfile(cfg.rois, [roi{1} '_seed.nii.gz'])) > 0;
    Y    = D(mask(:), :)';                            % time x voxels of the ROI
    Y    = Y - mean(Y);

    [~, ~, V] = svd(Y, 'econ');
    u_eig     = Y * V(:, 1);                          % signal of the ROI: first eigenvariate
    u_mean    = mean(Y, 2);                           % signal of the ROI: simple mean

    % part of the variance of all voxels that is reproduced by the signal u
    explained = @(u) 100 * norm(Y' * u)^2 / (norm(u) * norm(Y, 'fro'))^2;
    fprintf('%-5s eigenvariate %5.1f %%   mean %5.1f %%\n', roi{1}, explained(u_eig), explained(u_mean));
end
