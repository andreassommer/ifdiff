function dx = rhsKeepvar(~, x, p)
    helper = 5;
    dbgVal = 3*x(1) + p(2) + helper;
    ifdiff_keepvar(dbgVal);
    dbgVal = 2*dbgVal + helper;
    helper = 6;
    ifdiff_keepvar(dbgVal, helper);
    if x(1) > p(1)
        dx = 2;
    else
        %ifdiff_breakpoint();
        dx = 1;
    end
end