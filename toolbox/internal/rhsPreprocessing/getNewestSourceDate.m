function d = getNewestSourceDate(srcFiles)
% input: 
% output: datenum of the most recently modified source file (rhs + called functions)

d = 0;
for k = 1:numel(srcFiles)
    info = dir(srcFiles{k});
    if isempty(info)
        error('IFDIFF:RhsMissing', 'Source file "%s" no longer exists.', srcFiles{k});
    end
    d = max(d, info.datenum);
end
end