function dx = testPreprocessingLevel2(t,x,p)
% level 2 nested function with switch that is called by level 1 non-swichted nested
% function that again is called by a non-switched outer function
dx = zeros(2,1);
dx(1) = 0.01 * t.^2  +  x(2).^3;

if x(1) < p(1) + 0.3
    dx(2) = 0;
else
    if x(1) < p(1) + 0.5
        dx(2) = 5;
    else
        dx(2) = 0;
    end
end

end
