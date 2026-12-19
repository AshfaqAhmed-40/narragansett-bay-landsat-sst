function cmap = get_cmap(name, n)
%GET_CMAP  Colormap with n discrete colors (default 21).
%   Uses cmocean if available, otherwise a built-in fallback, so every
%   script runs without third-party code.
if nargin < 2; n = 21; end
if exist('cmocean', 'file') == 2
    cmap = cmocean(name, n);
    return
end
switch lower(name)
    case {'balance', 'curl', 'diff'}      % diverging blue-white-red
        anchors = [0.02 0.19 0.38; 0.26 0.58 0.77; 1 1 1; 0.84 0.38 0.30; 0.40 0 0.05];
        cmap = interp1(linspace(0,1,5), anchors, linspace(0,1,n));
    case {'thermal', 'amp', 'matter'}     % sequential warm
        cmap = hot(n + 4); cmap = flipud(cmap(3:end-2, :));
    otherwise                             % sequential cool
        cmap = parula(n);
end
end
