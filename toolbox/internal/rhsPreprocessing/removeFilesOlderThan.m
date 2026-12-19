function removeFilesOlderThan(folder, cutoff)
% delete generated function files that were created before the source was last edited

files = dir(fullfile(folder, '**', '*.m'));
files = files(~[files.isdir]);
for k = 1:numel(files)
    if files(k).datenum <= cutoff
        delete(fullfile(files(k).folder, files(k).name));
    end
end
end