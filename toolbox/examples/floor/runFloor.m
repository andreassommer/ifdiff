%% Setup
tspan = [0, 10.5];
y0 = [0; 0];
p = [];
rhs = @rhsFloorExplicit;

%% Solve
datahandle = prepareDatahandleForIntegration(rhs);
sol = solveODE(datahandle, tspan, y0, p);

%% Plot
t = linspace(tspan(1), tspan(end), 1e5);
y = deval(sol, t);
plot(t, y)
