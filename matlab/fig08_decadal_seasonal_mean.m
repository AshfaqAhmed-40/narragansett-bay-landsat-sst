%% Fig. 8 — Decadal seasonal means and their sampling uncertainty
% For each season and decade: mean SST and standard error (std / sqrt(N)).
% Requires TEMPv3.mat (large file, download via DOI; see data/README.md).
% Note: this reproduces the archived script, which maps seasonal means of
% the calibrated record. Fig. 8a in the paper shows anomalies.

%% 1. Basic configuration
clear; run(fullfile(fileparts(mfilename('fullpath')), 'config.m'));
DECADES = [1984 1990; 1991 2000; 2001 2010; 2011 2022];
SEASON_NAMES = {'Winter', 'Spring', 'Summer', 'Fall'};

%% 2. Calculations
S  = load_vars(DATA_DIR, 'TEMPv3.mat', {'TEMPv3'});          SST = S.TEMPv3; clear S
SE = load_vars(DATA_DIR, 'SeasonalityTides.mat', {'winter','spring','summer','fall'});
D  = load_vars(DATA_DIR, 'DateStamp.mat', {'DateStamp'});
yr = year(D.DateStamp.date);
seasonIdx = {SE.winter(:), SE.spring(:), SE.summer(:), SE.fall(:)};

nD = size(DECADES, 1);
MEAN = cell(4, nD); STDERR = cell(4, nD); COUNT = zeros(4, nD);
for s = 1:4
    for d = 1:nD
        inDecade = find(yr >= DECADES(d,1) & yr <= DECADES(d,2));
        idx = intersect(seasonIdx{s}, inDecade);
        COUNT(s, d)  = numel(idx);
        MEAN{s, d}   = flip(mean(SST(:,:,idx), 3, 'omitnan'), 1);
        STDERR{s, d} = flip(std(SST(:,:,idx), 0, 3, 'omitnan') ./ sqrt(numel(idx)), 1);
    end
end
disp(array2table(COUNT, 'RowNames', SEASON_NAMES, ...
    'VariableNames', compose('%d_%d', DECADES(:,1), DECADES(:,2))));

%% 3. Plot
close all; clc;
SAVE_FIG = true;   % false = only display
DPI      = 1200;

FIG_POS     = [100 100 1000 1200];
MEAN_CLIM   = {[0 7], [7 12], [16 24], [14 17]};   % per season (°C)
SE_CLIM     = [0 2];                               % °C
MEAN_CMAP   = get_cmap('thermal', 21);
SE_CMAP     = get_cmap('amp', 21);
BG_COLOR    = [0.5 0.5 0.5];
COAST_LW    = 1.5;
FONT_SIZE   = 12;
TITLE_FS    = 13;

panels = {MEAN, 'fig08_decadal_seasonal_mean'; STDERR, 'fig08_decadal_standard_error'};
for p = 1:2
    F = panels{p, 1};
    fig = figure('Color', 'w', 'Position', FIG_POS);
    tiledlayout(4, nD, 'TileSpacing', 'tight', 'Padding', 'compact');
    for s = 1:4
        for d = 1:nD
            ax = nexttile;
            draw_landmask(F{s, d}, COAST_LW);
            pcolor(F{s, d}); shading interp; axis image
            set(ax, 'Color', BG_COLOR);
            if p == 1
                colormap(ax, MEAN_CMAP); clim(MEAN_CLIM{s});
                if d == nD; cb = colorbar; cb.LineWidth = 2; cb.TickDirection = 'in'; end
            else
                colormap(ax, SE_CMAP); clim(SE_CLIM);
            end
            if s == 1; title(sprintf('%d–%d', DECADES(d,1), DECADES(d,2)), 'FontSize', TITLE_FS); end
            if d == 1; ylabel(SEASON_NAMES{s}); end
            style_axes(ax, FONT_SIZE, true);
        end
    end
    if p == 2
        cb = colorbar; cb.Layout.Tile = 'east'; cb.Label.String = 'Standard error (°C)';
        cb.LineWidth = 2; cb.TickDirection = 'in';
    end
    save_figure(fig, FIG_DIR, panels{p, 2}, DPI, SAVE_FIG);
end
