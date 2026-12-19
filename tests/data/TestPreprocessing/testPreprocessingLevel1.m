function dx = testPreprocessingLevel1(t,x,p)
% function with no non-differentiabilities that calls a
% level 1 nested function with non-differeniabilities

someRandomValue = sin(t);
cde = 5;
dx = testPreprocessingLevel2(t,x,p);

end