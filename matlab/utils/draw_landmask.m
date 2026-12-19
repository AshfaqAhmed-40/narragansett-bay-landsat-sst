function draw_landmask(field2d, lineWidth)
%DRAW_LANDMASK  Paint land (NaN pixels) white and outline the coastline.
if nargin < 2; lineWidth = 2; end
landMask = isnan(field2d);
contourf(gca, landMask, [0.5 0.5], 'EdgeColor', 'none', 'FaceColor', [1 1 1]);
hold on
C = contourc(double(landMask), [0.5 0.5]);
while ~isempty(C)
    len = C(2, 1);
    plot(C(1, 2:1+len), C(2, 2:1+len), 'k', 'LineWidth', lineWidth);
    C(:, 1:len+1) = [];
end
end
