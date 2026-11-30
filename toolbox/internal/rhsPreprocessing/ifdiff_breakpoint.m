function ifdiff_breakpoint(cond)
%IFDIFF_BREAKPOINT Conditional breakpoint for use in a RHS (or helper
%function). Stops in the debugger if cond is true. Use dbup to get to the
%workspace of the calling function.
%If no argument is passed, then the breakpoint becomes unconditional!
%The call is kept in the generated switching, jump and model functions, so
%it may also stop there.
%Variables used in cond are kept in these functions as well.
%
% INPUT:
%   cond - scalar conditional value for applying a keyboard interrupt
    if nargin < 1 || cond %%ifdiff:ignore
        keyboard %#ok<KEYBOARDFUN>
    end
end

