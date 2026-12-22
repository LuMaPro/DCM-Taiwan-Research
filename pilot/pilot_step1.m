%% PILOT - STEP 1: extract the ROI time series of one run
% Run section by section (Ctrl+Enter) and check the output of each one.

%% 1.1 Setup
cfg = config();
addpath(cfg.spm);
sub = 'm01';  ses = '5';  run = 1;       % pilot run

%% 1.2 Extract one time series per ROI
[Y, info] = extract_timeseries(cfg, sub, ses, run);

fprintf('\nFile: %s\n', info(1).file);
fprintf('Y: %d volumes x %d regions\n\n', size(Y));
disp(struct2table(rmfield(info, 'file')));

%% 1.3 Plot: time series + correlation between regions
figure('Name', 'Pilot step 1', 'Color', 'w', 'Position', [100 100 1100 450]);

subplot(1, 2, 1);
t = (0:size(Y, 1) - 1) * cfg.TR;
plot(t, Y + 3 * (0:size(Y, 2) - 1));     % one line per region, stacked
yticks(3 * (0:size(Y, 2) - 1)); yticklabels(cfg.roi_names);
xlabel('time (s)'); title('ROI time series'); axis tight;

subplot(1, 2, 2);
imagesc(corrcoef(Y), [-1 1]); colorbar; axis square;
xticks(1:numel(cfg.roi_names)); xticklabels(cfg.roi_names);
yticks(1:numel(cfg.roi_names)); yticklabels(cfg.roi_names);
title('Correlation (functional connectivity)');

%% 1.4 Save
outdir = fullfile(cfg.out, 'pilot');
if ~exist(outdir, 'dir'), mkdir(outdir); end
save(fullfile(outdir, sprintf('ts_sub-%s_ses-%s_run-%02d.mat', sub, ses, run)), ...
     'Y', 'info', 'cfg');
fprintf('Saved in %s\n', outdir);
