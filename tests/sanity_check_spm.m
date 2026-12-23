%% SANITY CHECK: our functions vs the original SPM12, on SPM's own human example
% Example: spectral DCM tutorial of the SPM manual (one human subject at rest,
% default mode network: PCC, mPFC, LIPC, RIPC).
% The same model is estimated twice: with the original SPM and with our
% functions. With the SPM default values, the outputs must be IDENTICAL.
% Run section by section, with MATLAB in the repository root.

%% 1. Setup
cfg = config();
addpath(cfg.spm);
example = 'C:\spDCM\spDCM\glm';                      % GLM folder of the SPM tutorial
outdir  = fullfile(cfg.out, 'sanity_spm_example');   % the tutorial folder is only read
if ~exist(outdir, 'dir'), mkdir(outdir); end

% SPM12 default values, fixed here: this test does not depend on config.m
cfg.bold = struct('nu0', 40.3, 'TE', 0.04, 'epsilon', 1, 'r0', 25, 'V0', 4);
cfg.hemo = struct('transit', 2, 'decay', 0.64, 'autoreg', 0.32, 'E0', 0.4, 'alpha', 0.32);

fprintf('Original SPM : %s\n', which('spm_dcm_fmri_csd'));
fprintf('Our function : %s\n', which('estimate_dcm'));

%% 2. Build the model of the tutorial, with SPM's own function
load(fullfile(example, 'SPM.mat'), 'SPM');
names = {'PCC', 'mPFC', 'LIPC', 'RIPC'};
voi   = fullfile(example, strcat('VOI_', names, '_1.mat'));

s = struct('delays', repmat(SPM.xY.RT / 2, 1, 4), 'TE', 0.04, ...
           'nonlinear', 0, 'two_state', 0, 'stochastic', 0, 'centre', 0, 'induced', 1, ...
           'a', ones(4), 'b', zeros(4, 4, 0), 'c', zeros(4, 1), 'd', zeros(4, 4, 0));
DCM0 = spm_dcm_specify_ui(SPM, voi, s);
fprintf('Model: %d regions (%s), %d volumes, TR %g s\n', ...
        DCM0.n, strjoin(DCM0.Y.name, ', '), DCM0.v, DCM0.Y.dt);

%% 3. Estimate with the original SPM
DCM_spm      = DCM0;
DCM_spm.name = fullfile(outdir, 'DCM_example_spm.mat');
DCM_spm      = spm_dcm_fmri_csd(DCM_spm);
fprintf('\nOriginal SPM: F = %.6f\n', DCM_spm.F);
save_window(fullfile(outdir, 'window_spm.png'));     % SPM's own estimation window

%% 4. Estimate with our functions
DCM_our      = DCM0;
DCM_our.name = fullfile(outdir, 'DCM_example_ours.mat');
DCM_our      = estimate_dcm(DCM_our, cfg);
fprintf('\nOur functions: F = %.6f\n', DCM_our.F);
save_window(fullfile(outdir, 'window_ours.png'));

%% 5. Compare every output
out = {'F',   'Free energy'
       'Ep',  'Parameters (includes the connections A)'
       'Cp',  'Uncertainty of the parameters'
       'Pp',  'Probability of each connection'
       'Hc',  'Predicted spectra (BOLD)'
       'Hs',  'Predicted spectra (neural)'
       'Rc',  'Residuals'
       'Ce',  'Error covariance'
       'dtf', 'Transfer functions'
       'ccf', 'Cross-correlation functions'
       'coh', 'Coherence'
       'fsd', 'Phase delay'};
n = size(out, 1);  MaxDifference = zeros(n, 1);  Identical = false(n, 1);
for i = 1:n
    a = full(spm_vec(DCM_spm.(out{i, 1})));
    b = full(spm_vec(DCM_our.(out{i, 1})));
    MaxDifference(i) = max(abs(a - b));
    Identical(i)     = isequaln(a, b);
end
fprintf('\n=== Original SPM vs our functions ===\n');
disp(table(out(:, 2), MaxDifference, Identical, 'VariableNames', {'Output', 'MaxDifference', 'Identical'}));

to = strcat('to_', names);  from = strcat('from_', names);
disp('Connections A, original SPM:');
disp(array2table(round(full(DCM_spm.Ep.A), 4), 'RowNames', to, 'VariableNames', from));
disp('Connections A, our functions:');
disp(array2table(round(full(DCM_our.Ep.A), 4), 'RowNames', to, 'VariableNames', from));

if all(Identical), disp('PASSED: exactly the same outputs as SPM.');
else,              disp('FAILED: there are differences, see the table.'); end

%% 6. Extra: compare with the result obtained by hand in the SPM interface
G = load(fullfile(example, 'DCM_DMN.mat'), 'DCM');
fprintf('\nF, SPM interface : %.6f\nF, original SPM  : %.6f\nF, our functions : %.6f\n', ...
        G.DCM.F, DCM_spm.F, DCM_our.F);
fprintf('Largest difference in A, interface vs ours: %g\n', ...
        full(max(abs(G.DCM.Ep.A(:) - DCM_our.Ep.A(:)))));

%% 7. Control: with another TE the result MUST change
% Shows that this test is able to detect a difference.
cfg2         = cfg;
cfg2.bold.TE = 0.014;
DCM_ctl      = DCM0;
DCM_ctl.name = fullfile(outdir, 'DCM_example_control.mat');
DCM_ctl      = estimate_dcm(DCM_ctl, cfg2);
fprintf('\nControl (TE = 0.014 s): F = %.6f, difference from SPM = %.4f\n', ...
        DCM_ctl.F, DCM_ctl.F - DCM_spm.F);

%% 8. Figures: the same plots for both results, saved in pairs (_spm / _ours)
pair = {DCM_spm, 'spm'; DCM_our, 'ours'};
for i = 1:2
    plot_csd_fit(pair{i, 1});
    exportgraphics(gcf, fullfile(outdir, ['spectra_' pair{i, 2} '.png']), 'Resolution', 110);
    plot_dcm_graph(pair{i, 1});
    exportgraphics(gcf, fullfile(outdir, ['graph_' pair{i, 2} '.png']), 'Resolution', 110);
end

% Connections and their probability: original | ours | difference
fig = figure('Color', 'w', 'Position', [60 60 1150 720]);
try, theme(fig, 'light'); end
fields = {'Ep', 'Connections A'; 'Pp', 'Probability Pp'};
half   = linspace(0, 1, 128)';
blue   = [0.16 0.47 0.84];  grey = [0.94 0.94 0.93];  red = [0.89 0.29 0.28];
cmap   = [blue + half .* (grey - blue); grey + half .* (red - grey)];
for r = 1:2
    a = full(DCM_spm.(fields{r, 1}).A);  b = full(DCM_our.(fields{r, 1}).A);
    M = {a, b, b - a};
    T = {'original SPM', 'our functions', 'difference (ours - SPM)'};
    for c = 1:3
        ax = subplot(2, 3, (r - 1) * 3 + c);
        imagesc(M{c}, max(abs(a(:))) * [-1 1]);  axis square;  colormap(ax, cmap);
        fmt = '%.4f';  if c == 3, fmt = '%g'; end
        for i = 1:4
            for j = 1:4
                text(j, i, sprintf(fmt, M{c}(i, j)), 'HorizontalAlignment', 'center', 'Color', 'k');
            end
        end
        set(ax, 'XTick', 1:4, 'XTickLabel', names, 'YTick', 1:4, 'YTickLabel', names, 'TickLength', [0 0]);
        xlabel('from');  ylabel('to');
        title({fields{r, 2}, T{c}});
    end
end
exportgraphics(fig, fullfile(outdir, 'matrices.png'), 'Resolution', 130);


function save_window(file)
% Saves the window that SPM draws during the estimation (last iteration).
w = spm_figure('FindWin', 'SI');
if isempty(w), return, end
try, theme(w, 'light'); end
for ax = findall(w, 'Type', 'axes')', ax.Title.FontSize = 9; end     % avoids overlapping titles
exportgraphics(w, file, 'Resolution', 110);
end
