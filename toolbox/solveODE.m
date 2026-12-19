function varargout = solveODE(datahandle, tspan, initialvalues, parameters)
% Integrate the preprocessed RHS with switching point detection.
% On detecting a SWP (marked by one or more ctrlifs changing value in a time step (t_i -> t_{i+1})), stop
% integration, find the exact switching point t_s. Then, extend the solution to just slightly past t_s and
% restart integration with the new model, checking for SWPs again.
% Notation: when a SWP t_s is found in the time step (t_i -> t_{i+1}), we write t1 := t_i, t2 := t_s, t3 := t_{i+1}.
%
% INPUT:
% 'datahandle':     data handle containing all the data
%                   for the switching point detection (calulated by
%                   prepareDatahandleForIntegration)
% 'tspan':          time interval of the integration
% 'initialvalues, parameters': initial values and parameters of the rhs
%
% OUTPUT:
% nargout = 1 -> ode solution object
% nargout = 2 -> ode solution object and datahandle with all data.

config = makeConfig;
initDatahandleFields(datahandle, tspan, initialvalues, parameters);

% check if unprocessed rhs file is newer than switching function file
% if yes, do the preprocessing again (by calling
% prepareDatahandleForIntegration with new rhs and same varargin)

data = datahandle.getData();
swFiles = dir(fullfile(data.paths.preprocessed_switchingFunction, '**', '*.m'));
swFiles = swFiles(~[swFiles.isdir]);
if ~isempty(swFiles)
    srcDates = zeros(1, numel(data.sourceFiles));
    for k = 1:numel(data.sourceFiles)
        info = dir(data.sourceFiles{k});
        if isempty(info)
            error('IFDIFF:solveODE:RhsMissing', 'Source file "%s" no longer exists.', data.sourceFiles{k});
        end
        srcDates(k) = info.datenum;
    end
    if max(srcDates) > min([swFiles.datenum])
        datahandle = prepareDatahandleForIntegration(data.rhsInput, data.prepareArgs{:});
    end
end

solveODE_firstTime(datahandle)
switch_detected = checkForSwitchingIndices(datahandle);

% Prepare class instances for switching/jump/model functions.
solveODE_setupFunctionStores(datahandle);

while switch_detected
    % cut last step in solution_until_t3 and it becomes solution_until_t1
    solveODE_solution_until_t1(datahandle)

    solveODE_getSwitchingFunctions(datahandle);

    solveODE_computeSwitchingPoint(datahandle);

    extendODEuntilSwitch(datahandle);

    % Determine state jump, if any
    jumpCtrlifIndices = solveODE_getJumpIndices(datahandle);
    data = datahandle.getData();
    if length(jumpCtrlifIndices) > 1
        error('IFDIFF:Jumps', 'Multiple jumps apply to the switch at t=%.16g\n', data.SWP_detection.switchingpoints{end});
    elseif isempty(jumpCtrlifIndices)
        data.SWP_detection.jumpFunction{end + 1} = [];
        datahandle.setData(data);
    else
        data.SWP_detection.jumpFunction{end + 1} = solveODE_getJumpFunction(datahandle, jumpCtrlifIndices);
        datahandle.setData(data);
    end

    % Set the starting value and signature for the next stage
    solveODE_prepareNextStage(datahandle);

    % chattering/inconsistent switching? --> filippov regime
    chattering = solveODE_recognizeFilippovSwitching(datahandle);
    if chattering
        solveODE_setFilippovRHS(datahandle);
        % extend solution from t2 until end of filippov regime
        extendODE_filippov_regime(datahandle);
        if checkForSwitchingIndices(datahandle)
            error('IFDIFF:switchInFilippov', 'Switching during or right after Filippov mode.');
        end

        % Filippov sliding mode integration has stopped
        data = datahandle.getData();
        if data.SWP_detection.t2 == tspan(2)
            % Reached end of integration timespan.
            data.sliding = extendODE_filippov_regime_cleanup(data.sliding);
            datahandle.setData(data);
            break;
        end

        % Left the Filippov sliding mode. Must continue integration with new model.
        if config.debugMode
            fprintf('Left Filippov regime.\n');
        end
        solveODE_prepareNextStageFilippov(datahandle);
    end

    % extend solution object from t2 ongoing until the next switch occurs
    extendODE_t2_to_tend_with_SWP_detection(datahandle);

    switch_detected = checkForSwitchingIndices(datahandle);
end

varargout = solveODE_assembleOutput(datahandle, nargout);

end
