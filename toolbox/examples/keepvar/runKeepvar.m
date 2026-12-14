integrator = @ode45;
t0 = 0;
tf = 20;
timeinterval = [t0,tf];
initstates   = 1;
p            = [5.437, 4];
odeoptions = odeset( 'AbsTol', 1e-20, 'RelTol', 1e-12, 'MaxStep', 1000);

%%
fprintf('Preprocessing...\n  ');
filename = 'rhsKeepvar';
th = tic();
dhandle = prepareDatahandleForIntegration(filename, 'integrator', integrator, 'options', odeoptions);
time_prepare = toc(th); fprintf('Took %g seconds\n', time_prepare);

%%
fprintf('Integration with ifdiff/%s...\n  ', func2str(integrator));
th = tic();
sol_ifdiff = solveODE(dhandle, timeinterval, initstates, p);
time_ifdiff = toc(th); fprintf('Took %g seconds\n', time_ifdiff);
