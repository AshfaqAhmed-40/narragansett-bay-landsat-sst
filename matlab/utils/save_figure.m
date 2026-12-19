function save_figure(fig, figDir, fileName, dpi, doSave)
%SAVE_FIGURE  Export a figure as PNG at the requested resolution.
if ~doSave; return; end
outFile = fullfile(figDir, [fileName '.png']);
exportgraphics(fig, outFile, 'Resolution', dpi);
fprintf('Saved %s\n', outFile);
end
