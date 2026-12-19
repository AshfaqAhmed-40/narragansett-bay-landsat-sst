%% Fig. 9 — Leading EOF modes of SST (Landsat 7 and 8 scenes only)
% EOFs via singular value decomposition of the normalized SST matrix
% (time x space). Reports the variance explained by each mode.
% Narragansett Bay requires TEMPv3.mat (large file, DOI download).

%% 1. Basic configuration
clear; run(fullfile(fileparts(mfilename('fullpath')), 'config.m'));
BAY     = 'MtHope';   % 'MtHope' (data included) or 'Narragansett'
N_MODES = 5;

%% 2. Calculations
switch BAY
    case 'Narragansett'
        S = load_vars(DATA_DIR, 'TEMPv3.mat', {'TEMPv3'}); SST = S.TEMPv3;
    case 'MtHope'
        S = load_vars(DATA_DIR, 'MtHopeTEMPv3.mat', {'MtHopeTEMPv3'}); SST = S.MtHopeTEMPv3;
end
clear S
D = load_vars(DATA_DIR, 'DateStamp.mat', {'DateStamp'});
dates    = D.DateStamp.date;
satNames = table2cell(D.DateStamp(:, 3));

% Outlier screening as in the archived code (filloutliers operates along
% the first array dimension here).
SST = filloutliers(SST, 'linear', 3);

keep  = ~contains(satNames, 'landsat_5');   % exclude Landsat 5 (paper, Sec. 5.4)
SST   = SST(:, :, keep);
dates = dates(keep);
[ny, nx, nt] = size(SST);

X = reshape(SST, ny * nx, nt)';             % time x space
valid = ~all(isnan(X), 1);                  % drop land / never-observed pixels
X = X(:, valid);
X = fillmissing(X, 'linear', 1, 'EndValues', 'nearest');
X = X ./ std(X(:), 'omitnan');              % normalize as in the paper

[U, Sig, V] = svds(X, N_MODES);
explained = diag(Sig).^2 ./ sum(X(:).^2);   % fraction of total variance
for k = 1:N_MODES
    fprintf('EOF%d: %.1f%% of variance\n', k, 100 * explained(k));
end

eofMap = nan(ny * nx, N_MODES);
eofMap(valid, :) = V;
eofMap = flip(reshape(eofMap, ny, nx, N_MODES), 1);

[p1, f] = plomb(U(:,1), dates, [], 10, 'power');
p2      = plomb(U(:,2), dates, [], 10, 'power');
f       = f * 86400 * 365.2425;             % cycles per year

%% 3. Plot
close all; clc;
SAVE_FIG = true;   % false = only display
DPI      = 1200;

MAP_POS    = [100 100 900 600];
TS_POS     = [100 100 1000 600];
EOF1_CMAP  = get_cmap('tempo', 21);
EOF2_CMAP  = get_cmap('curl', 21);
BG_COLOR   = [0.5 0.5 0.5];
COAST_LW   = 1.5;
FONT_SIZE  = 14;
C1         = [0 0 1];  C2 = [0.64 0.08 0.18];
LW1        = 2.5;      LW2 = 2;
TS_YLIM    = [-0.35 0.35];
SPEC_XLIM  = [0.1 10];
LEGEND_FS  = 13;

fig1 = figure('Color', 'w', 'Position', MAP_POS);
tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:2
    ax = nexttile;
    draw_landmask(eofMap(:,:,k), COAST_LW);
    contourf(eofMap(:,:,k), 50, 'EdgeColor', 'none'); axis image
    set(ax, 'Color', BG_COLOR);
    if k == 1
        colormap(ax, EOF1_CMAP);
    else
        colormap(ax, EOF2_CMAP); lim = max(abs(eofMap(:,:,2)), [], 'all'); clim([-lim lim]);
    end
    cb = colorbar; cb.Label.String = 'Normalized unit'; cb.LineWidth = 2; cb.TickDirection = 'in';
    title(sprintf('EOF%d (%.0f%%)', k, 100 * explained(k)));
    style_axes(ax, FONT_SIZE, true);
end
save_figure(fig1, FIG_DIR, ['fig09_eof_maps_' BAY], DPI, SAVE_FIG);

fig2 = figure('Color', 'w', 'Position', TS_POS);
tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; hold on
plot(dates, U(:,1), 'Color', C1, 'LineWidth', LW1);
plot(dates, U(:,2), 'Color', C2, 'LineWidth', LW2);
ylim(TS_YLIM); grid on; xlabel('Year'); ylabel('Normalized unit');
legend('EOF1', 'EOF2', 'Location', 'northwest', 'FontSize', LEGEND_FS);
style_axes(gca, FONT_SIZE);
nexttile
loglog(f, p1, 'Color', C1, 'LineWidth', LW1); hold on
loglog(f, p2, 'Color', C2, 'LineWidth', LW2);
xlim(SPEC_XLIM); grid on; xlabel('Frequency (year^{-1})'); ylabel('Power');
legend('EOF1', 'EOF2', 'Location', 'northwest', 'FontSize', LEGEND_FS);
style_axes(gca, FONT_SIZE);
save_figure(fig2, FIG_DIR, ['fig09_eof_timeseries_' BAY], DPI, SAVE_FIG);
