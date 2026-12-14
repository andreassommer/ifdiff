function datahandle = createDatahandle(preprocessed)

config = makeConfig();

% if 'local' flag in chosen in config, use the rhs directory to put
% the preprocessed function directories in
if strcmpi(char(config.folderToUse), 'local')
    baseDir = char(preprocessed.rhs_path);
else
    baseDir = config.savePreprocessedFunctionsDirectoryTo;
end

% build the output directories for preprocessed functions
preprocessed.path = fullfile(baseDir, config.preprocessedFunctionsDirectoryName);
preprocessed.SwitchingFunctionsPath = fullfile(preprocessed.path, config.switchingFunctionsDirectoryName);
preprocessed.JumpFunctionsPath      = fullfile(preprocessed.path, config.jump.jumpFunctionsDirectoryName);
preprocessed.ModelFunctionsPath     = fullfile(preprocessed.path, config.modelFunctionsDirectoryName);

% collect all required directories for creation checks
paths = {preprocessed.path, preprocessed.SwitchingFunctionsPath, ...
         preprocessed.JumpFunctionsPath, preprocessed.ModelFunctionsPath};
% create any missing directories before using the paths
for i = 1:numel(paths)
    if ~isfolder(paths{i})
        [ok, msg] = mkdir(paths{i});
        if ~ok
            error('IFDIFF:createDatahandle:MkdirFailed', ...
                  'Could not create folder "%s": %s', paths{i}, msg);
        end
    end
end
% add the preprocessed tree and subfolders to path
addpath(genpath(preprocessed.path));

% export rhs
filepath_rhs = fullfile(preprocessed.path, [preprocessed.rhs{2,1}, '.m']);

% Debug Code (needs to be removed later)
% fprintf('baseDir:   [%s]\n', baseDir);
% fprintf('path:      [%s]\n', preprocessed.path);
% fprintf('file:      [%s]\n', filepath_rhs);
% fprintf('folder exists: %d\n', isfolder(preprocessed.path));

tempFile = fopen(filepath_rhs, 'w');
treeStr = preprocessed.rhs{3,1}.tree2str;
% fprintf doesn't write the raw chars by default, which we want here however
fprintf(tempFile, '%s\n', treeStr);
fclose(tempFile);

if ~isempty(preprocessed.fcn)
    % export other functions in rhs
    l = size(preprocessed.fcn, 2);
    for i = 1:l
        filename = preprocessed.fcn{2,i};
        filepath = fullfile(preprocessed.path, [filename, '.m']);
        fcn = preprocessed.fcn{3,i};
        tempFile = fopen(filepath, 'w');
        treeStr = fcn.tree2str;
        % fprintf doesn't write the raw chars by default, which we want here however
        fprintf(tempFile, '%s\n', treeStr);
        fclose(tempFile);
    end
end

data.mtreeplus = cell(3,1 + size(preprocessed.fcn,2));
data.mtreeplus(:,1) = preprocessed.rhs(1:3,:);
data.mtreeplus(:,2:end) = preprocessed.fcn(1:3,:);

data.paths.preprocessed_rhs = preprocessed.path;
data.paths.preprocessed_switchingFunction = preprocessed.SwitchingFunctionsPath;
data.paths.preprocessed_jumpFunction = preprocessed.JumpFunctionsPath;
data.paths.preprocessed_modelFunction = preprocessed.ModelFunctionsPath;

data.caseCtrlif = config.caseCtrlif.default;

datahandle = makeClosure(data);
end
