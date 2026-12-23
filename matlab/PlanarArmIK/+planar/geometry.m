function g = geometry()
%GEOMETRY Dimensions in mm, positive joint rotation counterclockwise.
g.L1 = 228;
g.L2 = 144;
g.offset = 50.4;
g.center = [161.22 161.22];
g.length = [g.L2 hypot(g.L2,g.offset)];
g.phi = [0 -atan2(g.offset,g.L2)];
g.inner = abs(g.L1-g.length);
g.outer = g.L1+g.length;
end
