function style_axes(ax, fontSize, hideTicks)
%STYLE_AXES  House style: ticks inside, box line width 2, bold font.
if nargin < 1 || isempty(ax); ax = gca; end
if nargin < 2; fontSize = 14; end
if nargin < 3; hideTicks = false; end
box(ax, 'on');
set(ax, 'TickDir', 'in', 'LineWidth', 2, 'FontSize', fontSize, ...
    'FontWeight', 'bold', 'Layer', 'top');
if hideTicks
    set(ax, 'XTick', [], 'YTick', []);
end
end
