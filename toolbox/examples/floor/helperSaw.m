function out = helperSaw(t, last_floor)
% --- temp ramp rate sawtooth
ampl = 8.0;
if (t - last_floor*2.0) <= 1.0
    out = ampl + 2.0; % even
else
    out = -ampl + 2.0; % uneven
end
end

