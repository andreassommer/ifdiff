function restoreFile(filename, content)
    % helper for for restoring the original testPreprocessingOuterfunction
    % in testRegenerateSwitchingFunctions

    fid = fopen(filename, 'w');
    fprintf(fid, '%s', content);
    fclose(fid);

end