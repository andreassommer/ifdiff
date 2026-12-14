function dy = rhsFloorExplicit(t, y, p)
last_floor = y(2);

dy = zeros(2, 1);
dy(1) = last_floor;

% Update floor
floor_input = t;
if ifdiff_jumpif(floor_input - (last_floor + 1), 1)
    ifdiff_update([0; 1]);
end

if ifdiff_jumpif(floor_input - last_floor, -1)
    ifdiff_update([0; -1]);
end
end
