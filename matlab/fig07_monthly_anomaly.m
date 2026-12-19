%% Fig. 7 — Monthly mean SST anomaly (season and trend removed)
% Twelve monthly maps arranged by season (DJF, MAM, JJA, SON).

%% 1. Basic configuration
clear; run(fullfile(fileparts(mfilename('fullpath')), 'config.m'));
BAY = 'Narragansett';   % 'Narragansett' or 'MtHope'

%% 2. Calculations
switch BAY
    case 'Narragansett'
        S = load_vars(DATA_DIR, 'Bay_monthly_anomaly.mat'); A = S.Bay_monthly_anomaly;
    case 'MtHope'
        S = load_vars(DATA_DIR, 'MtHope_monthly_anomaly.mat'); A = S.MtHope_monthly_anomaly;
end
A = flip(A, 1);
MONTH_ORDER = [12 1 2, 3 4 5, 6 7 8, 9 10 11];
MONTH_NAMES = {'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'};
for k = 1:12
    m = MONTH_ORDER(k);
    fprintf('%s: bay-mean anomaly %+.2f C\n', MONTH_NAMES{m}, mean(A(:,:,m), 'all', 'omitnan'));
end

%% 3. Plot
close all; clc;
SAVE_FIG = true;   % false = only display
DPI      = 1200;

FIG_POS     = [100 100 760 1060];
CLIM        = [-3 3];
CMAP        = get_cmap('balance', 21);
BG_COLOR    = [192 192 192] / 255;
N_LEVELS    = 150;
COAST_LW    = 1.5;
FONT_SIZE   = 12;
LABEL_FS    = 12;
CB_FONT     = 16;
CB_LABEL    = '(°C)';

fig = figure('Color', 'w', 'Position', FIG_POS);
tl = tiledlayout(4, 3, 'TileSpacing', 'tight', 'Padding', 'compact');
for k = 1:12
    m = MONTH_ORDER(k);
    nexttile
    draw_landmask(A(:,:,m), COAST_LW);
    contourf(A(:,:,m), N_LEVELS, 'EdgeColor', 'none');
    set(gca, 'Color', BG_COLOR); colormap(gca, CMAP); clim(CLIM); axis image
    text(0.97, 0.06, MONTH_NAMES{m}, 'Units', 'normalized', ...
        'HorizontalAlignment', 'right', 'FontWeight', 'bold', 'FontSize', LABEL_FS);
    style_axes(gca, FONT_SIZE, true);
end
cb = colorbar; cb.Layout.Tile = 'east'; cb.FontSize = CB_FONT; cb.FontWeight = 'bold';
cb.Label.String = CB_LABEL; cb.LineWidth = 2; cb.TickDirection = 'in';
save_figure(fig, FIG_DIR, ['fig07_monthly_anomaly_' BAY], DPI, SAVE_FIG);
