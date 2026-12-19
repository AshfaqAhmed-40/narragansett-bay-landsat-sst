function S = load_vars(dataDir, fileName, varNames)
%LOAD_VARS  Load named variables and fail with a clear message if missing.
filePath = fullfile(dataDir, fileName);
if ~isfile(filePath)
    error(['Missing %s. Small files ship with the repository; large files ' ...
        'are downloaded from https://doi.org/10.26300/pqpe-fe67 ' ...
        '(see data/README.md).'], fileName);
end
if nargin < 3
    S = load(filePath);
else
    S = load(filePath, varNames{:});
end
end
