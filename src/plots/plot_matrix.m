function plot_matrix(M, names, name, type, file)
% PLOT_MATRIX  Save a connectivity matrix as an image.
%
%   plot_matrix(A,  names, 'mouse01  sess5 run1', 'effective',  'sess5_run1.png')
%   plot_matrix(FC, names, 'mouse01  sess5 run1', 'functional', 'sess5_run1.png')
%
%   effective  : A in Hz, row = TO, column = FROM
%   functional : correlation (r) between the time series of the regions
%
% Red = positive, blue = negative. Same colour scale (-1 to 1) in every image.

n   = numel(names);
g   = linspace(0, 1, 128)';
mid = [0.94 0.94 0.94];  blue = [0.12 0.35 0.75];  red = [0.80 0.15 0.15];

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 620 540]);
try, theme(fig, 'light'); end %#ok<TRYNC>
imagesc(M, [-1 1]);  axis square;
colormap(fig, [blue + (mid - blue) .* g; mid + (red - mid) .* g]);
cb = colorbar;
xticks(1:n); xticklabels(names);
yticks(1:n); yticklabels(names);
if strcmp(type, 'effective')
    cb.Label.String = 'Hz';  xlabel('from');  ylabel('to');
else
    cb.Label.String = 'r';
end
for i = 1:n
    for j = 1:n
        col = [0.1 0.1 0.1]; if abs(M(i, j)) > 0.6, col = [1 1 1]; end
        text(j, i, sprintf('%.2f', M(i, j)), 'Color', col, ...
             'HorizontalAlignment', 'center', 'FontSize', 11);
    end
end
title({[upper(type(1)) type(2:end) ' connectivity'], name});
exportgraphics(fig, file, 'Resolution', 100);
close(fig);
end
