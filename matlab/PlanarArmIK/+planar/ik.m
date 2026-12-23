function [q,reachable] = ik(g,xy,tool,branch)
%IK Closed-form planar IK. tool 1 = spreader, 2 = nozzle.
% branch is the sign of the virtual elbow angle. Output q is physical [q1 q2].
% Outside the annulus q is the radial boundary pose, as in the HTML cycle.
% Interactive callers must check reachable before accepting a target.
r = hypot(xy(1),xy(2));
reachable = r >= g.inner(tool)-1e-10 && r <= g.outer(tool)+1e-10;
b = g.length(tool);
c = (r^2-g.L1^2-b^2)/(2*g.L1*b);
beta = branch*acos(max(-1,min(1,c)));
q = [atan2(xy(2),xy(1))-atan2(b*sin(beta),g.L1+b*cos(beta)), ...
     beta-g.phi(tool)];
end
