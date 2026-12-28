function A = model_output(dcmfile)
% MODEL_OUTPUT  Step 3: read the result of the DCM (effective connectivity).
%
%   A = model_output(dcmfile)
%
%   dcmfile : DCM saved by model_estimation (step 2)
%   A       : effective connectivity in Hz (row = TO, column = FROM)
%
% Shows the quality of the fit, A and its probability (Pp), and saves the
% graph of the connections next to dcmfile.

load(dcmfile, 'DCM');
names = DCM.Y.name;
[folder, file] = fileparts(dcmfile);
fprintf('\nLoaded %s  (F = %.4f)\n', file, DCM.F);

% --- 1. Quality of the fit (SPM diagnostics) -----------------------------------
D = spm_dcm_fmri_check(DCM, true);       % true = no figure
q = D.diagnostics;
fprintf('\nVariance explained   : %6.1f %%   (should be > 10 %%)\n', q(1));
fprintf('Largest connection   : %6.2f Hz  (should be > 0.125 Hz)\n', q(2));
fprintf('Effective parameters : %6.1f     (should be >= 1)\n', q(3));

% --- 2. Matrix A: effective connectivity (Hz) ------------------------------------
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

% --- 3. Graph of the connections (Pp > 0.95) ---------------------------------------
plot_dcm_graph(DCM, 0.95);
graph = fullfile(folder, [strrep(file, 'DCM_', 'graph_') '.png']);
exportgraphics(gcf, graph, 'Resolution', 150);
fprintf('Graph saved in %s\n', graph);
end
