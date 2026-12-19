%% Fig. 12 — Distribution of H(t)·T(t) and bootstrapped means
% Tests whether Landsat and buoys agree on the sign of the tide-temperature
% covariance at a buoy location, with and without the seasonal cycle.

%% 1. Basic configuration
clear; run(fullfile(fileparts(mfilename('fullpath')), 'config.m'));
BUOY_ID = 13;      % 11 or 13
N_BOOT  = 10000;   % bootstrap resamples (paper: 10,000)
rng(42);           % reproducible bootstrap

%% 2. Calculations
S = load_vars(DATA_DIR, sprintf('B%d_HT.mat', BUOY_ID));
T = rmmissing(S.T);
H_L = S.Landsat_Time.HeightSeries;
TS_L = S.L_Bid{1};  TD_L = S.LD_Bid{1};

nz = @(x) x ./ std(x, 'omitnan');   % scale by standard deviation (Sec. 5.5.2)
HT.buoy_seasonal    = nz(T.H) .* nz(T.Temp);
HT.landsat_seasonal = nz(H_L) .* nz(TS_L);
HT.buoy_deseason    = nz(T.H) .* nz(T.D_Temp);
HT.landsat_deseason = nz(H_L) .* nz(TD_L);

names = fieldnames(HT);
for i = 1:numel(names)
    x = HT.(names{i}); x = x(~isnan(x)); HT.(names{i}) = x;
    BOOT.(names{i}) = bootstrp(N_BOOT, @mean, x);
end

rows = {}; vals = [];
for i = 1:numel(names)
    for kind = {'raw', 'boot'}
        if strcmp(kind{1}, 'raw'); x = HT.(names{i}); else; x = BOOT.(names{i}); end
        rows{end+1, 1} = sprintf('%s (%s)', names{i}, kind{1}); %#ok<SAGROW>
        vals(end+1, :) = [mean(x), std(x), skewness(x), kurtosis(x)]; %#ok<SAGROW>
    end
end
STATS = array2table(vals, 'RowNames', rows, 'VariableNames', {'Mean','Std','Skewness','Kurtosis'});
disp(STATS)

%% 3. Plot
close all; clc;
SAVE_FIG = true;   % false = only display
DPI      = 1200;

FIG_POS      = [100 100 1100 850];
BUOY_FACE    = [0.30 0.75 0.93];  BUOY_FIT    = [0.64 0.08 0.18];
LANDSAT_FACE = [0.93 0.69 0.13];  LANDSAT_FIT = [0 0 0];
RAW_XLIM     = {[-20 20], [-6 6]};
BOOT_XLIM    = [-0.4 0.4];
N_BINS_BUOY  = 500;
FONT_SIZE    = 14;
TITLE_STR    = {'With seasons', 'Deseasonalized'};

fig = figure('Color', 'w', 'Position', FIG_POS);
tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
pairs = {'buoy_seasonal', 'landsat_seasonal'; 'buoy_deseason', 'landsat_deseason'};
for c = 1:2
    nexttile; hold on
    hb = histfit(HT.(pairs{c,1}), N_BINS_BUOY, 'kernel');
    set(hb(1), 'FaceColor', BUOY_FACE, 'EdgeColor', 'none'); set(hb(2), 'Color', BUOY_FIT);
    hl = histfit(HT.(pairs{c,2}));
    set(hl(1), 'FaceColor', LANDSAT_FACE); set(hl(2), 'Color', LANDSAT_FIT);
    xlim(RAW_XLIM{c}); title(TITLE_STR{c}); xlabel('H(t)T(t) / \sigma_H\sigma_T');
    legend([hb(1) hl(1)], 'Buoy', 'Landsat', 'Location', 'northwest');
    style_axes(gca, FONT_SIZE);
end
for c = 1:2
    nexttile; hold on
    hl = histfit(BOOT.(pairs{c,2}));
    set(hl(1), 'FaceColor', LANDSAT_FACE); set(hl(2), 'Color', LANDSAT_FIT);
    hb = histfit(BOOT.(pairs{c,1}));
    set(hb(1), 'FaceColor', BUOY_FACE, 'EdgeColor', 'none'); set(hb(2), 'Color', BUOY_FIT);
    xlim(BOOT_XLIM); title(['Bootstrapped mean, ' lower(TITLE_STR{c})]);
    xlabel('Mean of H(t)T(t) / \sigma_H\sigma_T');
    legend([hl(1) hb(1)], 'Landsat', 'Buoy', 'Location', 'northwest');
    style_axes(gca, FONT_SIZE);
end
save_figure(fig, FIG_DIR, sprintf('fig12_ht_histogram_buoy%d', BUOY_ID), DPI, SAVE_FIG);
