function s = startCycle(g)
%STARTCYCLE Initialise the two physical poses sharing the same pan centre.
s.spreader = planar.ik(g,g.center,1,1);
s.nozzle = planar.ik(g,g.center,2,1);
s.q = s.spreader;
s.target = g.center;
s.phase = "INITIAL_WAIT";
s.elapsed = 0;
s.phaseTime = 0;
s.theta = 0;
s.sweep = 0;
s.puddle = 0;
s.trail = zeros(0,2);
end
