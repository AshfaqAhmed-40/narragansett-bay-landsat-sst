function run_all_figures()
%RUN_ALL_FIGURES  Run every figure script; skip those whose data are absent.
scripts = {'fig01b_satellite_vs_insitu', 'fig06_warming_trend', 'fig07_monthly_anomaly', ...
           'fig08_decadal_seasonal_mean', 'fig09_eof_modes', 'fig10_tidal_snr', ...
           'fig11_ht_diagram', 'fig12_ht_histogram'};
here = fileparts(mfilename('fullpath'));
for i = 1:numel(scripts)
    status = run_one(fullfile(here, [scripts{i} '.m']));
    fprintf('%-8s %s\n', status, scripts{i});
end
end

function status = run_one(scriptPath)
% Runs in its own workspace, so each script's "clear" cannot affect the loop.
try
    run(scriptPath);
    status = '[ok]';
catch err
    status = '[skip]';
    fprintf('         %s\n', err.message);
end
end
