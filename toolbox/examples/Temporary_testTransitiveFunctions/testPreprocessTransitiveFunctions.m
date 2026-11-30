% Test transitive function calls preprocessing
integrator = @ode45;
t0 = 0;
tf = 20;
timeinterval = [t0,tf];
initstates   = [1  0 ];
p            = 5.437;
odeoptions = odeset( 'AbsTol', 1e-20, 'RelTol', 1e-12, 'MaxStep', 1000);

dhandle_transitive = prepareDatahandleForIntegration('outerfunction', 'integrator', ...
    integrator, 'options', odeoptions);
dhandle_canonical = prepareDatahandleForIntegration('rhsCanonicalExample', ...
    'integrator', integrator, 'options', odeoptions);
 
solution_canonical = solveODE(dhandle_canonical, timeinterval, initstates, p);
solution_transitive = solveODE(dhandle_transitive, timeinterval, initstates, p);


t  = linspace(t0, tf, 1000);
y1 = deval(solution_canonical,  t);
y2 = deval(solution_transitive, t);
%disp(y1)
%disp(y2)
%disp(error)
tol = 1e-14;
assert(max(abs(solution_canonical.y - solution_transitive.y), [], 'all') <= tol);
assert(max(abs(y2-y1), [], 'all') <= tol);
assert(isequal(solution_canonical.x, solution_transitive.x));

% Plain ode45 on the unpreprocessed chain, no toolbox
sol_plain = ode45(@outerfunction, timeinterval, initstates, odeoptions, p);
y3 = deval(sol_plain, t);
assert(max(abs(y3 - y1), [], 'all') > tol, 'Test cannot detect missing preprocessing')