function plot_csd_fit(DCM, part)
% PLOT_CSD_FIT  Observed vs predicted cross spectra, one panel per pair.
%
%   plot_csd_fit(DCM)          % real part
%   plot_csd_fit(DCM, 'imag')  % imaginary part (phase lag)
%
%   Panel (i,j) = cross spectrum between region i and region j.
%   Diagonal = spectrum of each region alone (its power per frequency).
%   Blue dotted = measured data, red solid = model prediction.
%   The matrix is symmetric (real) / antisymmetric (imag): the panels below
%   the diagonal repeat the ones above.

if nargin < 2, part = 'real'; end
f = str2func(part);                     % real() or imag()

Hz   = DCM.Hz;                          % frequencies (Hz)
obs  = DCM.Y.csd;                       % measured   (freq x n x n)
pred = DCM.Hc;                          % predicted  (freq x n x n)
if iscell(obs),  obs  = obs{1};  end
if iscell(pred), pred = pred{1}; end
names = DCM.Y.name;
n     = numel(names);

fig = figure('Name', ['Cross spectra (' part ')'], 'Color', 'w', ...
             'Position', [80 60 1000 850]);
try, theme(fig, 'light'); end           % readable also if MATLAB is in dark mode
for i = 1:n
    for j = 1:n
        subplot(n, n, (i - 1) * n + j);
        plot(Hz, f(obs(:, i, j)), ':', 'Color', [0 0.3 0.9], 'LineWidth', 2); hold on;
        plot(Hz, f(pred(:, i, j)), 'r-', 'LineWidth', 1.2); hold off;
        axis tight; grid on; xticks([0.05 0.1]);
        if i == j
            title(names{i}, 'FontWeight', 'bold');
        else
            title(sprintf('%s - %s', names{i}, names{j}), 'FontWeight', 'normal');
        end
        if i == n, xlabel('Hz'); end
    end
end
legend({'data', 'model'}, 'Position', [0.91 0.94 0.07 0.04]);
sgtitle(sprintf('Cross spectra (%s part): data vs model', part));
end
