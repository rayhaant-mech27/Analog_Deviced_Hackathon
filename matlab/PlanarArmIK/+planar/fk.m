function points = fk(g,q)
%FK Rows are base, elbow, spreader, nozzle. Columns are X and Y in mm.
a = sum(q);
elbow = g.L1*[cos(q(1)) sin(q(1))];
spreader = elbow+g.L2*[cos(a) sin(a)];
nozzle = spreader+g.offset*[sin(a) -cos(a)];
points = [0 0; elbow; spreader; nozzle];
end
