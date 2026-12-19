%% Fig. 10 — Tidal-phase SST anomaly composites and their significance
% Composites of deseasonalized, detrended SST for low, flood, high and ebb
% tide in summer (JJA) and winter (DJF), with a per-pixel signal-to-noise
% test (Sec. 5.5.1). Requires Desdet_Month_Bay_v3.mat (DOI download).

%% 1. Basic configuration
clear; run(fullfile(fileparts(mfilename('fullpath')), 'config.m'));
ALPHA = 0.05;   % one-sided significance level
% SNR = mu^2 / (sigma/sqrt(N))^2 is a squared t-statistic. The published
% figure compared it with the critical t-value. Set true to compare with
% the squared critical value instead (see docs/CHANGES.md).
SQUARE_T_CRIT = false;

%% 2. Calculations
S  = load_vars(DATA_DIR, 'Desdet_Month_Bay_v3.mat', {'Desdet_Month_Bay_v3'});
SST = S.Desdet_Month_Bay_v3; clear S
DS = load_vars(DATA_DIR, 'DATE_SECTIONS.mat');
ST = load_vars(DATA_DIR, 'SeasonalityTides.mat');
P  = merge_structs(DS, ST);   % idx_low/flood/high/ebb and summer/winter

nt = size(SST, 3);
toMask = @(idx) ismember((1:nt)', idx(:));
seasonMask = {toMask(P.summer), toMask(P.winter)};
tideMask   = {toMask(P.idx_low), toMask(P.idx_flood), toMask(P.idx_high), toMask(P.idx_ebb)};
SEASONS = {'Summer', 'Winter'};  TIDES = {'Low', 'Flood', 'High', 'Ebb'};

MAP = cell(8, 1); SIG = cell(8, 1); COUNT = zeros(8, 1); LABEL = cell(8, 1);
k = 0;
for s = 1:2
    for t = 1:4
        k = k + 1;
        stack     = SST(:, :, seasonMask{s} & tideMask{t});
        COUNT(k)  = size(stack, 3);
        mu        = mean(stack, 3, 'omitnan');
        sd        = std(stack, 0, 3, 'omitnan');      % same composite as mu
        snr       = mu.^2 .* COUNT(k) ./ sd.^2;
        tcrit     = tinv(1 - ALPHA, COUNT(k) - 1);
        if SQUARE_T_CRIT; tcrit = tcrit^2; end
        MAP{k}    = flip(mu, 1);
        SIG{k}    = flip(double(snr > tcrit), 1);
        SIG{k}(isnan(MAP{k})) = NaN;
        LABEL{k}  = sprintf('%s %s (N=%d)', SEASONS{s}, TIDES{t}, COUNT(k));
        fprintf('%-24s significant pixels: %.0f%%\n', LABEL{k}, ...
            100 * mean(SIG{k}(~isnan(SIG{k}))));
    end
end

%% 3. Plot
close all; clc;
SAVE_FIG = true;   % false = only display
DPI      = 1200;

FIG_POS    = [50 100 1850 520];
CLIM       = [-1.5 1.5];
CMAP       = get_cmap('balance', 21);
SIG_CMAP   = [1 1 1; 0 0.5 1];   % not significant / significant
COAST_LW   = 1.5;
FONT_SIZE  = 11;
TITLE_FS   = 11;

fig = figure('Color', 'w', 'Position', FIG_POS);
tiledlayout(2, 8, 'TileSpacing', 'tight', 'Padding', 'compact');
for k = 1:8
    ax = nexttile(k);
    draw_landmask(MAP{k}, COAST_LW);
    pcolor(MAP{k}); shading flat; axis image
    colormap(ax, CMAP); clim(CLIM);
    title(LABEL{k}, 'FontSize', TITLE_FS);
    style_axes(ax, FONT_SIZE, true);
end
cb = colorbar(ax); cb.Label.String = 'Temperature anomaly (°C)'; cb.LineWidth = 2; cb.TickDirection = 'in';
for k = 1:8
    ax = nexttile(8 + k);
    draw_landmask(MAP{k}, COAST_LW);
    pcolor(SIG{k}); shading flat; axis image
    colormap(ax, SIG_CMAP); clim([0 1]);
    style_axes(ax, FONT_SIZE, true);
end
cb = colorbar(ax, 'Ticks', [0.25 0.75], 'TickLabels', {'< t_{95%}', '> t_{95%}'});
cb.LineWidth = 2; cb.TickDirection = 'in';
save_figure(fig, FIG_DIR, 'fig10_tidal_snr', DPI, SAVE_FIG);

%% Local function
function S = merge_structs(A, B)
S = A; f = fieldnames(B);
for i = 1:numel(f); S.(f{i}) = B.(f{i}); end
end
