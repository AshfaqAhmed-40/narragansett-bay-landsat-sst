%% Fig. 1b — Buoy-calibrated Landsat SST versus in-situ buoy temperature
% Applies the bias model of Eq. (1), T_s' = T_s + m*T + n, with the
% Table 1 coefficients, then compares satellite and buoy temperatures at
% all 13 RIDEM buoys for Landsat 5, 7 and 8.

%% 1. Basic configuration
clear; run(fullfile(fileparts(mfilename('fullpath')), 'config.m'));

% Table 1 coefficients (5-fold cross-validation)
SAT   = {'L5', 'L7', 'L8'};
M     = [-0.0167, -0.1068, -0.1304];
N     = [ 1.1880,  1.6711,  2.2719];

% Which temperature enters the m*T term:
%   'satellite' follows Eq. (1) of the paper (recommended).
%   'buoy'      reproduces the archived plotting script, which used the
%               buoy temperature (see docs/CHANGES.md).
BIAS_INPUT = 'satellite';

%% 2. Calculations (no computation after this section)
Lsat = cell(1, 3); Lbuoy = cell(1, 3);
for k = 1:3
    S   = load_vars(DATA_DIR, ['Landsat' SAT{k}(2) '.mat']);
    tbl = S.(['Landsat' SAT{k}(2)]);
    Tb  = tbl.(['BuoyTemp_' SAT{k}]);
    Ts  = tbl.(['SatelliteTemp_' SAT{k}]);
    if strcmp(BIAS_INPUT, 'satellite'); Tin = Ts; else; Tin = Tb; end
    Lsat{k}  = Ts + M(k) .* Tin + N(k);
    Lbuoy{k} = Tb;
end

allSat  = cell2mat(cellfun(@(x) x(:), Lsat,  'UniformOutput', false)');
allBuoy = cell2mat(cellfun(@(x) x(:), Lbuoy, 'UniformOutput', false)');
ok      = ~isnan(allSat) & ~isnan(allBuoy);
stats.rmsd = sqrt(mean((allSat(ok) - allBuoy(ok)).^2));
stats.bias = mean(allSat(ok) - allBuoy(ok));
stats.r    = corr(allSat(ok), allBuoy(ok));
fprintf('All buoys: RMSD = %.2f C, mean bias = %.2f C, r = %.3f (n = %d)\n', ...
    stats.rmsd, stats.bias, stats.r, nnz(ok));

%% 3. Plot
close all; clc;
SAVE_FIG = true;   % false = only display
DPI      = 1200;

FIG_POS      = [100 100 700 760];
AX_LIM       = [0 35];
FONT_SIZE    = 18;
MARKER_SIZE  = 7;
MARKER_EDGE  = 'k';
MARKERS      = {'o','^','*','>','x','s','d','+','v','.','<','p','h'};
BUOY_COLORS  = turbo(13);
ONE2ONE_STY  = 'r--';
ONE2ONE_LW   = 3;
LEGEND_LOC   = 'southeast';
LEGEND_FS    = 13;

fig = figure('Color', 'w', 'Position', FIG_POS);
hold on
for k = 1:3
    for b = 1:13
        plot(Lbuoy{k}(:, b), Lsat{k}(:, b), MARKERS{b}, ...
            'MarkerFaceColor', BUOY_COLORS(b, :), 'MarkerEdgeColor', MARKER_EDGE, ...
            'MarkerSize', MARKER_SIZE, 'LineWidth', 0.75, 'HandleVisibility', 'off');
    end
end
plot(AX_LIM, AX_LIM, ONE2ONE_STY, 'LineWidth', ONE2ONE_LW, 'DisplayName', '1:1 line');
h = gobjects(1, 13);
for b = 1:13
    h(b) = plot(NaN, NaN, MARKERS{b}, 'MarkerFaceColor', BUOY_COLORS(b, :), ...
        'MarkerEdgeColor', MARKER_EDGE, 'MarkerSize', MARKER_SIZE + 2, ...
        'DisplayName', sprintf('Buoy %d', b));
end
legend([h, findobj(gca, 'DisplayName', '1:1 line')], 'Location', LEGEND_LOC, 'FontSize', LEGEND_FS);
xlim(AX_LIM); ylim(AX_LIM); axis square; grid on
xlabel('In-situ temperature (°C)'); ylabel('Satellite temperature (°C)');
style_axes(gca, FONT_SIZE);
save_figure(fig, FIG_DIR, 'fig01b_satellite_vs_insitu', DPI, SAVE_FIG);
