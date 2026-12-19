d = fullfile(tempdir, 'ifdiffCheck');  mkdir(d);
copyfile(which('rhsCanonicalExample'), d);  addpath(d);
opts = {'integrator', @ode45, 'options', odeset('AbsTol',1e-12,'RelTol',1e-8)};

dh = prepareDatahandleForIntegration('rhsCanonicalExample', opts{:});

getSw  = @(dh) dir(fullfile(dh.getData().paths.preprocessed_switchingFunction, '**', '*.m'));
showSw = @(dh) disp(table({getSw(dh).name}', {getSw(dh).date}', 'VariableNames', {'name', 'date'}));

disp(dh.getData().sourceFiles')                                  % must list the copied rhs file
disp(datetime(dh.getData().lastedited, 'ConvertFrom', 'datenum'))
%%
sol1 = solveODE(dh, [0 20], [1 0], 5.437);
showSw(dh)                                                       % note names and dates