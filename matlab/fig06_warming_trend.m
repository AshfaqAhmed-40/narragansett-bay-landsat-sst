%% Fig. 6 — Annual mean SST and warming trend, 1984–2022
% (a) Yearly mean SST with spatial and temporal sampling uncertainty for
%     Narragansett Bay and Mt. Hope Bay. (b) Per-pixel linear trend.

%% 1. Basic configuration
clear; run(fullfile(fileparts(mfilename('fullpath')), 'config.m'));
PLOT_BAY_MAP = isfile(fullfile(DATA_DIR, 'BayTEMPmean_v3.mat')); % large file (DOI download)

%% 2. Calculations
B  = load_vars(DATA_DIR, 'BayAnnualTrend.mat');
MH = load_vars(DATA_DIR, 'MtHopeAnnualTrend.mat');

% Slope of the saved trend lines, printed so results can be checked
pB  = polyfit(B.x(:),  B.trendLine(:),  1);
pMH = polyfit(MH.x(:), MH.trendLine(:), 1);
fprintf('Narragansett Bay trend: %.3f C/yr | Mt. Hope Bay trend: %.3f C/yr\n', pB(1), pMH(1));

mapMH = load_vars(DATA_DIR, 'MtHopeTEMPmean_v3.mat', {'MtHopeTEMPv3trnd'});
mapMH = flipud(mapMH.MtHopeTEMPv3trnd);
if PLOT_BAY_MAP
    mapB = load_vars(DATA_DIR, 'BayTEMPmean_v3.mat', {'TEMPv3trnd'});
    mapB = flipud(mapB.TEMPv3trnd);
end

%% 3. Plot
close all; clc;
SAVE_FIG = true;   % false = only display
DPI      = 1200;

% --- panel (a): time series
TS_POS        = [100 100 1300 650];
TS_FONT       = 18;
TS_XLIM       = [1984 2022];
TS_YLIM       = [9 17];
NB_COLOR      = [0 0 0];      MH_COLOR      = [0.85 0 0];
NB_SPATIAL    = [0.55 0.55 0.55]; NB_TEMPORAL = [0.35 0.35 0.35];
MH_SPATIAL    = [0.65 0 0];   MH_TEMPORAL   = [0.45 0 0];
SPATIAL_ALPHA = 0.35;         TEMPORAL_ALPHA = 0.6;
MEAN_LW       = 3;            TREND_LW      = 4;
LEGEND_LOC    = 'southeast';  LEGEND_FS     = 13;

% --- panel (b): trend maps
MAP_POS       = [100 100 700 900];
MAP_CLIM      = [-0.04 0.04];  % C per year
MAP_CMAP      = get_cmap('balance', 21);
MAP_BG        = [0.15 0.15 0.15];
MAP_FONT      = 16;
CB_LABEL      = '°C yr^{-1}';

fig1 = figure('Color', 'w', 'Position', TS_POS); hold on
band = @(x, y, d, c, a) patch([x(:); flipud(x(:))], [y(:)-d(:); flipud(y(:)+d(:))], ...
    c, 'FaceAlpha', a, 'EdgeColor', 'none');
band(B.x,  B.Mean,  B.sd,     NB_SPATIAL,  SPATIAL_ALPHA);
band(B.x,  B.Mean,  B.std_T,  NB_TEMPORAL, TEMPORAL_ALPHA);
plot(B.x,  B.Mean,  '-',  'Color', NB_COLOR, 'LineWidth', MEAN_LW);
plot(B.x,  B.trendLine, '--', 'Color', NB_COLOR, 'LineWidth', TREND_LW);
band(MH.x, MH.Mean, MH.sd,    MH_SPATIAL,  SPATIAL_ALPHA);
band(MH.x, MH.Mean, MH.std_T, MH_TEMPORAL, TEMPORAL_ALPHA);
plot(MH.x, MH.Mean, '-',  'Color', MH_COLOR, 'LineWidth', MEAN_LW);
plot(MH.x, MH.trendLine, '--', 'Color', MH_COLOR, 'LineWidth', TREND_LW);
legend({'N. Bay: spatial sampling uncertainty', 'N. Bay: temporal sampling uncertainty', ...
    'N. Bay: yearly mean', 'N. Bay: trend', ...
    'Mt. Hope Bay: spatial sampling uncertainty', 'Mt. Hope Bay: temporal sampling uncertainty', ...
    'Mt. Hope Bay: yearly mean', 'Mt. Hope Bay: trend'}, ...
    'Location', LEGEND_LOC, 'FontSize', LEGEND_FS, 'NumColumns', 2);
xlim(TS_XLIM); ylim(TS_YLIM); grid on
xlabel('Year'); ylabel('Temperature (°C)');
title('Annual mean temperature for the bays');
style_axes(gca, TS_FONT);
save_figure(fig1, FIG_DIR, 'fig06a_annual_mean', DPI, SAVE_FIG);

maps = {mapMH}; names = {'fig06b_trend_MtHope'};
if PLOT_BAY_MAP; maps = [{mapB}, maps]; names = [{'fig06b_trend_Narragansett'}, names]; end
for k = 1:numel(maps)
    f = figure('Color', 'w', 'Position', MAP_POS);
    draw_landmask(maps{k});
    pcolor(maps{k}); shading interp
    set(gca, 'Color', MAP_BG); colormap(gca, MAP_CMAP); clim(MAP_CLIM);
    cb = colorbar; cb.Label.String = CB_LABEL; cb.LineWidth = 2; cb.TickDirection = 'in';
    axis image
    style_axes(gca, MAP_FONT, true);
    save_figure(f, FIG_DIR, names{k}, DPI, SAVE_FIG);
end
