function dx = level1(t,x,p)
% function with no non-differentiabilities that calls a
% function level2 with non-differeniabilities

someRandomValue = sin(t);
cde = 5;
dx = level2(t,x,p);

end