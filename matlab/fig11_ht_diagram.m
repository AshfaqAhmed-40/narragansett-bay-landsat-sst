%% Fig. 11 — Sea level (H*) versus temperature (T*) at a buoy location
% Z-scored water level against z-scored temperature, with and without the
% seasonal cycle, for Landsat pixels at the buoy and for the buoy itself.

%% 1. Basic configuration
clear; run(fullfile(fileparts(mfilename('fullpath')), 'config.m'));
BUOY_ID = 13;   % 11 (upper bay) or 13 (near the mouth)

%% 2. Calculations
S = load_vars(DATA_DIR, sprintf('B%d_HT.mat', BUOY_ID));
z = @(x) (x - mean(x, 'omitnan')) ./ std(x, 'omitnan');

H_L  = z(S.Landsat_Time.HeightSeries);   % water level at Landsat overpass
ST_L = z(S.L_Bid{1});                    % Landsat SST, with seasons
DT_L = z(S.LD_Bid{1});                   % Landsat SST, deseasonalized
H_B  = z(S.T.H);                         % water level at buoy samples
ST_B = z(S.T.Temp);                      % buoy temperature, with seasons
DT_B = z(S.T.D_Temp);                    % buoy temperature, deseasonalized

PANELS = {H_L, ST_L, 'Landsat, with seasons'; H_L, DT_L, 'Landsat, deseasonalized'; ...
          H_B, ST_B, 'Buoy, with seasons';    H_B, DT_B, 'Buoy, deseasonalized'};
for k = 1:4
    ok = ~isnan(PANELS{k,1}) & ~isnan(PANELS{k,2});
    fprintf('%-26s corr(H*,T*) = %+.3f (n = %d)\n', PANELS{k,3}, ...
        corr(PANELS{k,1}(ok), PANELS{k,2}(ok)), nnz(ok));
end

%% 3. Plot
close all; clc;
SAVE_FIG = true;   % false = only display
DPI      = 1200;

FIG_POS      = [100 100 1200 1100];
AX_LIM       = [-4 4];
SEASON_COLOR = [0.85 0.33 0.10];
DESEAS_COLOR = [0 0.45 0.74];
DOT_SIZE     = 4;
MEAN_MARKER  = 'pk';  MEAN_SIZE = 18;
FONT_SIZE    = 18;

fig = figure('Color', 'w', 'Position', FIG_POS);
tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:4
    nexttile; hold on
    c = SEASON_COLOR; if mod(k, 2) == 0; c = DESEAS_COLOR; end
    plot(PANELS{k,1}, PANELS{k,2}, '.', 'Color', c, 'MarkerSize', DOT_SIZE);
    plot(mean(PANELS{k,1}, 'omitnan'), mean(PANELS{k,2}, 'omitnan'), MEAN_MARKER, ...
        'MarkerSize', MEAN_SIZE, 'MarkerFaceColor', 'k');
    xline(0, 'k-'); yline(0, 'k-');
    axis square; xlim(AX_LIM); ylim(AX_LIM); grid on
    xlabel('H^*'); ylabel('T^*'); title(PANELS{k,3});
    style_axes(gca, FONT_SIZE);
end
sgtitle(sprintf('Buoy %d', BUOY_ID), 'FontWeight', 'bold');
save_figure(fig, FIG_DIR, sprintf('fig11_ht_diagram_buoy%d', BUOY_ID), DPI, SAVE_FIG);
