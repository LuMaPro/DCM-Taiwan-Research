function plot_dcm_graph(DCM, pthr)
% PLOT_DCM_GRAPH  Effective connectivity (matrix A) drawn as a graph.
%
%   plot_dcm_graph(DCM)          % show connections with probability > 0.95
%   plot_dcm_graph(DCM, 0.99)    % stricter threshold
%
%   Nodes  : regions, placed on a circle (in the order of the model).
%   Arrows : connection FROM one region TO another, value in Hz.
%            red = excitatory (+), blue = inhibitory (-),
%            thickness = strength. Only connections with Pp > pthr.
%            Dot = where the arrow starts (source), head = where it ends
%            (target); every arrow has its own start and end point.
%   Inside each node: self-inhibition (Hz), always negative.

if nargin < 2, pthr = 0.95; end

A     = full(DCM.Ep.A);
Pp    = full(DCM.Pp.A);
names = DCM.Y.name;
n     = numel(names);

% node positions: on a circle, first region at the top, clockwise
ang = pi / 2 - 2 * pi * (0:n - 1)' / n;
pos = 3 * [cos(ang) sin(ang)];

fig = figure('Name', 'DCM graph', 'Color', 'w', 'Position', [150 80 800 760]);
try, theme(fig, 'light'); end
hold on; axis equal off;

R    = 0.7;                             % node radius (plot units)
del  = 9 * pi / 180;                    % angular offset of the arrow ends
wmax = max(abs(A(~eye(n))));            % for line widths

for k = 1:n                             % nodes first (arrows start on their border)
    t = linspace(0, 2 * pi, 60);
    fill(pos(k, 1) + R * cos(t), pos(k, 2) + R * sin(t), [0.95 0.95 0.95], ...
         'EdgeColor', 'k', 'LineWidth', 1.5);
    text(pos(k, 1), pos(k, 2) + 0.12, names{k}, 'HorizontalAlignment', 'center', ...
         'FontWeight', 'bold', 'FontSize', 12);
    self = -exp(A(k, k)) / 2;           % self-inhibition in Hz (SPM convention)
    text(pos(k, 1), pos(k, 2) - 0.22, sprintf('self %.2f', self), ...
         'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', [0.4 0.4 0.4]);
end

for j = 1:n                             % from
    for i = 1:n                         % to
        if i == j || Pp(i, j) <= pthr, continue, end
        % each arrow leaves/arrives at its OWN point on the node border:
        % shifted by +del from the straight line, so A->B and B->A (and
        % arrows to other regions) never share a start or an end point
        d  = atan2(pos(i, 2) - pos(j, 2), pos(i, 1) - pos(j, 1));
        p0 = pos(j, :) + R * [cos(d + del),      sin(d + del)];        % start
        p1 = pos(i, :) + R * [cos(d + pi - del), sin(d + pi - del)];   % end
        col = [0.85 0.1 0.1];  if A(i, j) < 0, col = [0.1 0.3 0.85]; end
        draw_arrow(p0, p1, A(i, j), col, 0.8 + 3 * abs(A(i, j)) / wmax);
    end
end

title({'Effective connectivity (Hz)', ...
       sprintf('Pp > %.2f   |   red = excitatory, blue = inhibitory', pthr)});
hold off;
end


function draw_arrow(p0, p1, val, col, lw)
% Curved arrow from point p0 (start, on the source border) to point p1
% (tip, on the target border). Start = small dot, end = arrow head.
d   = p1 - p0;  L = norm(d);  u = d / L;
nrm = [-u(2) u(1)];                     % perpendicular (always to the same side)
c   = (p0 + p1) / 2 + 0.12 * L * nrm;   % control point of the curve
t   = linspace(0, 1, 80)';
B   = (1 - t).^2 * p0 + 2 * (1 - t) .* t * c + t.^2 * p1;    % Bezier curve

h   = 0.28;                             % arrow head length
dir = (p1 - c) / norm(p1 - c);          % direction of the curve at the tip
pr  = [-dir(2) dir(1)];
keep = vecnorm(B - p1, 2, 2) > 0.8 * h; % line stops at the base of the head
plot(B(keep, 1), B(keep, 2), '-', 'Color', col, 'LineWidth', lw);
patch(p1(1) + [0, -h * dir(1) + 0.3 * h * pr(1), -h * dir(1) - 0.3 * h * pr(1)], ...
      p1(2) + [0, -h * dir(2) + 0.3 * h * pr(2), -h * dir(2) - 0.3 * h * pr(2)], ...
      col, 'EdgeColor', col);
plot(p0(1), p0(2), 'o', 'MarkerSize', 4, 'MarkerFaceColor', col, 'MarkerEdgeColor', col);

% value at the middle of the curve
m = B(round(end / 2), :);
text(m(1), m(2), sprintf('%.2f', val), 'FontSize', 8, 'Color', col, ...
     'HorizontalAlignment', 'center', 'BackgroundColor', 'w', 'Margin', 0.5);
end
