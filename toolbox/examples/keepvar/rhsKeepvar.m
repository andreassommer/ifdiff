function dx = rhsKeepvar(~, x, p)
    dbgVal = 3*x(1) + p(2);
    ifdiff_keepvar(dbgVal);
    if x(1) > p(1)
        dx = 2;
    else
        dx = 1;
    end
end