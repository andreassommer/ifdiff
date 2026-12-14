function dy = rhsSaw(t, y, p) 
dy = helperSaw(t, floor(t / 2.0));
end
