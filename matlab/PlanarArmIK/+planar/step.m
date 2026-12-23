function s = step(g,p,s,dt)
%STEP Advance the reference state machine by one frame in seconds.
if s.phase == "COMPLETE"
    return
end
s.elapsed = s.elapsed+dt;
s.phaseTime = s.phaseTime+dt;
switch s.phase
    case "INITIAL_WAIT"
        if s.phaseTime >= p.wait
            s.phase = "MOVE_TO_NOZZLE";
            s.phaseTime = 0;
        end
    case {"MOVE_TO_NOZZLE","MOVE_TO_SPREADER"}
        t = min(1,s.phaseTime/p.transition);
        h = t^2*(3-2*t);
        toNozzle = s.phase == "MOVE_TO_NOZZLE";
        if toNozzle
            s.q = s.spreader+h*(s.nozzle-s.spreader);
        else
            s.q = s.nozzle+h*(s.spreader-s.nozzle);
        end
        points = planar.fk(g,s.q);
        s.target = points(3+toNozzle,:);
        if t == 1
            s.target = g.center;
            s.phaseTime = 0;
            if toNozzle
                s.q = s.nozzle;
                s.phase = "DISPENSE_WAIT";
            else
                s.q = s.spreader;
                s.phase = "SPIRAL_SPREAD";
                s.trail = g.center;
            end
        end
    case "DISPENSE_WAIT"
        s.puddle = min(1,s.phaseTime/p.dispense);
        if s.puddle == 1
            s.phase = "MOVE_TO_SPREADER";
            s.phaseTime = 0;
        end
    case {"SPIRAL_SPREAD","CLOSING_SWEEP"}
        lastAngle = p.turns*2*pi;
        if s.phase == "SPIRAL_SPREAD"
            progress = min(1,s.theta/lastAngle);
            mult = 0.15+0.85*(1-progress)^p.decel;
            s.theta = min(lastAngle,s.theta+p.speed*mult*(dt*60));
            angle = s.theta;
            radius = p.radius*(angle/lastAngle)^p.pitch;
            if angle >= lastAngle
                s.phase = "CLOSING_SWEEP";
                s.phaseTime = 0;
            end
        else
            s.sweep = min(2*pi,s.sweep+p.speed*0.15*(dt*60));
            radius = p.radius;
            angle = lastAngle+s.sweep;
            if s.sweep >= 2*pi
                s.phase = "COMPLETE";
            end
        end
        s.target = g.center+radius*[cos(angle) sin(angle)];
        s.q = planar.ik(g,s.target,1,1);
        s.trail(end+1,:) = s.target;
end
end
