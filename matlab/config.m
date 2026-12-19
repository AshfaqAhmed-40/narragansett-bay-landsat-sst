%% CONFIG — the only file you should need to edit
% Every figure script calls this first. Paths are relative to the
% repository, so the code runs on any machine after cloning.

REPO_ROOT = fileparts(fileparts(mfilename('fullpath')));
DATA_DIR  = fullfile(REPO_ROOT, 'data');              % .mat files live here
FIG_DIR   = fullfile(REPO_ROOT, 'figures', 'matlab'); % figures are saved here

addpath(fullfile(REPO_ROOT, 'matlab', 'utils'));

% Optional: cmocean colormaps (Thyng et al., 2016). Download cmocean.m from
% https://github.com/chadagreene/cmocean and place it in matlab/external/.
% Without it, get_cmap.m falls back to built-in colormaps.
addpath(fullfile(REPO_ROOT, 'matlab', 'external'));

if ~exist(FIG_DIR, 'dir'); mkdir(FIG_DIR); end
