function fig = planarArmLab()
%PLANARARMLAB Interactive two-link SCARA kinematics and dosa spreading cycle.
% Run planarArmLab from this folder. Close the window to release its timer.
g = planar.geometry();
p = planar.settings();
s = planar.startCycle(g);
toolNames = ["Spreader","Nozzle"];
tool = 1;
branch = 1;
q = s.q;
goal = g.center;
manualTrail = zeros(0,2);
moving = false;
playing = false;
startQ = q;
travel = [0 0];
motionTime = 0;
clockId = tic;
remainder = 0;
circle = linspace(0,2*pi,361)';
unit = [cos(circle) sin(circle)];
ink = [0.12 0.12 0.12];
paper = [1 1 1];
blue = [0 0.447 0.741];
orange = [0.85 0.325 0.098];
green = [0.12 0.48 0.27];
cyan = [0.12 0.56 0.65];
ochre = [0.66 0.46 0.13];
screen = get(groot,'ScreenSize');
w = min(1280,max(760,screen(3)-60));
h = min(810,max(540,screen(4)-90));
fig = uifigure('Name','Planar 2R inverse kinematics','Visible','off', ...
    'Position',[max(10,(screen(3)-w)/2) max(35,(screen(4)-h)/2) w h], ...
    'Color',paper,'Tag','PlanarArmLab');
body = uigridlayout(fig,[1 2],'ColumnWidth',{'1x',348},'Padding',[15 14 15 14], ...
    'ColumnSpacing',18,'BackgroundColor',paper);
view = uigridlayout(body,[2 1],'RowHeight',{'1x',28},'Padding',[0 2 0 0], ...
    'RowSpacing',2,'BackgroundColor',paper);
right = uigridlayout(body,[2 1],'RowHeight',{176,'1x'}, ...
    'Padding',[0 0 0 0],'RowSpacing',8,'BackgroundColor',paper);
stats = uigridlayout(right,[7 2],'RowHeight',{28,20,20,20,20,20,20}, ...
    'ColumnWidth',{145,'1x'},'RowSpacing',3,'Padding',[8 3 0 3],'BackgroundColor',paper);
heading = label(stats,'Kinematic solution',16,ink);
heading.FontWeight = 'bold'; at(heading,1,[1 2]);
names = {'Phase','Simulation time','Active tool','Tool position (x, y)','Shoulder angle q1','Elbow angle q2'};
readout = gobjects(1,numel(names));
for k = 1:numel(names)
    at(label(stats,names{k},13,ink),k+1,1);
    readout(k) = label(stats,'',13,ink); at(readout(k),k+1,2);
end
phaseLabel = readout(1); elapsed = readout(2); toolLabel = readout(3);
values = readout(4:6);
left = uitabgroup(right,'Tag','ModeTabs');
cycleTab = uitab(left,'Title','Dosa cycle');
pointTab = uitab(left,'Title','Explore points');

controls = uigridlayout(cycleTab,[11 3],'Scrollable','on','ColumnWidth',{140,'1x',34}, ...
    'RowHeight',{32,25,27,27,27,25,27,27,27,27,27}, ...
    'RowSpacing',5,'ColumnSpacing',6,'Padding',[12 12 12 12],'BackgroundColor',paper);
bar = uigridlayout(controls,[1 2],'Padding',[0 0 0 0],'ColumnWidth',{'1x','1x'},'BackgroundColor',paper);
at(bar,1,[1 3]);
play = uibutton(bar,'Text','Play','ButtonPushedFcn',@playCycle);
uibutton(bar,'Text','Reset','ButtonPushedFcn',@resetCycle);
section(controls,'Sequence timing',2);
section(controls,'Spreading parameters',6);
slider('wait','Initial wait (s)',[0 5],0.1,3);
slider('dispense','Dispense time (s)',[0.5 8],0.1,4);
slider('transition','Transition time (s)',[0.2 2],0.1,5);
slider('radius','Maximum radius (mm)',[50 144],1,7);
slider('turns','Spiral turns',[3 25],1,8);
slider('pitch','Pitch factor',[1 4],0.1,9);
slider('speed','Base speed (rad/frame)',[0.1 1.5],0.05,10);
slider('decel','Deceleration factor',[0 5],0.1,11);

manual = uigridlayout(pointTab,[13 2],'Scrollable','on','ColumnWidth',{'1x','1x'}, ...
    'RowHeight',{25,34,24,32,24,32,24,32,35,48,32,24,'1x'}, ...
    'Padding',[15 14 15 14],'RowSpacing',5,'BackgroundColor',paper);
section(manual,'Target a tool centre',1);
hint = label(manual,'Click the plot, enter X and Y, or sample a reachable point.',12,ink);
hint.WordWrap = 'on'; at(hint,2,[1 2]);
at(label(manual,'Tool centre',12,ink),3,[1 2]);
pickTool = uidropdown(manual,'Items',{'Axis 3  /  Spreader','Axis 4  /  Nozzle'}, ...
    'ItemsData',[1 2],'Value',1,'ValueChangedFcn',@changeTool,'Tag','Tool');
at(pickTool,4,[1 2]);
at(label(manual,'Inverse solution',12,ink),5,[1 2]);
pickBranch = uidropdown(manual,'Items',{'Positive acos  /  reference','Negative acos'}, ...
    'ItemsData',[1 -1],'Value',1,'ValueChangedFcn',@changeBranch,'Tag','Branch');
at(pickBranch,6,[1 2]);
at(label(manual,'X (mm)',12,ink),7,1); at(label(manual,'Y (mm)',12,ink),7,2);
xField = uieditfield(manual,'numeric','Value',goal(1),'Tag','TargetX');
yField = uieditfield(manual,'numeric','Value',goal(2),'Tag','TargetY');
at(xField,8,1); at(yField,8,2);
at(uibutton(manual,'Text','Move to target','ButtonPushedFcn',@typedTarget),9,1);
at(uibutton(manual,'Text','Random point','ButtonPushedFcn',@randomTarget),9,2);
notice = label(manual,'',12,ink); notice.WordWrap = 'on'; at(notice,10,[1 2]);
at(uibutton(manual,'Text','Clear motion trace','ButtonPushedFcn',@clearTrace),11,[1 2]);

ax = uiaxes(view,'Tag','Workspace','BackgroundColor',paper);
ax.Color = paper; ax.XColor = ink; ax.YColor = ink;
ax.FontSize = 12; ax.Box = 'on'; ax.GridAlpha = 0.13; ax.GridColor = [0 0 0];
axis(ax,'equal'); hold(ax,'on'); xlim(ax,[-415 415]); ylim(ax,[-415 415]);
ax.XTick = -400:100:400; ax.YTick = ax.XTick;
xlabel(ax,'x relative to shoulder (mm)'); ylabel(ax,'y relative to shoulder (mm)');
title(ax,'Planar 2R inverse kinematics','FontSize',16);
grid(ax,'on'); ax.Layer = 'top';
disableDefaultInteractivity(ax); ax.Toolbar.Visible = 'off';
ax.ButtonDownFcn = @plotTarget;
xline(ax,0,':','Color',[0.55 0.55 0.55]); yline(ax,0,':','Color',[0.55 0.55 0.55]);
% Quadrilateral faces leave the central unreachable disc open.
n = size(unit,1);
faces = [(1:n-1)' (2:n)' (n+2:2*n)' (n+1:2*n-1)'];
band = patch(ax,'Faces',faces,'Vertices',[g.outer(1)*unit;g.inner(1)*unit], ...
    'FaceColor',blue,'FaceAlpha',0.035,'EdgeColor','none');
outer = stroke(g.outer(1)*unit,[0.46 0.52 0.56],1,'-');
inner = stroke(g.inner(1)*unit,[0.46 0.52 0.56],1,'-');
pan = stroke(g.center+p.radius*unit,[0.48 0.48 0.48],1,'--');
mark(g.center,'+',[0.38 0.38 0.38],7);
puddle = patch(ax,nan,nan,[0.93 0.77 0.45],'EdgeColor','none','FaceAlpha',0.40);
trail = stroke([nan nan],ochre,1.5,'-');
ring = stroke([nan nan],green,1,'-');
arm1 = stroke([nan nan],blue,4,'-');
arm2 = stroke([nan nan],orange,4,'-');
tab = stroke([nan nan],cyan,2.5,'-');
mark([0 0],'o',ink,7);
elbow = mark([nan nan],'o',ink,7);
spreader = mark([nan nan],'o',green,7);
nozzle = mark([nan nan],'o',cyan,6); nozzle.MarkerFaceColor = cyan;
pulse = stroke([nan nan],cyan,1.5,'-');
cross = mark([nan nan],'x',[0.65 0.12 0.12],9);
pointNames = {'J_1','J_2','S','N'};
pointText = gobjects(1,4);
for k = 1:4
    pointText(k) = text(ax,0,0,pointNames{k},'FontSize',11,'FontWeight','bold', ...
        'Color',ink,'Clipping','on','HorizontalAlignment','center');
end
set(ax.Children,'HitTest','off','PickableParts','none');
lg = legend(ax,[arm1 arm2 tab],{'L_1 = 228 mm','L_2 = 144 mm','Nozzle offset = 50.4 mm'}, ...
    'Location','southoutside','Orientation','horizontal','Box','off','FontSize',10);
lg.AutoUpdate = 'off';
foot = uigridlayout(view,[1 2],'ColumnWidth',{90,'1x'},'Padding',[12 0 4 0],'BackgroundColor',paper);
envelope = uicheckbox(foot,'Text','Envelope','Value',true, ...
    'ValueChangedFcn',@(~,~)refresh(),'Tag','Envelope');
reachLabel = label(foot,'',12,ink);
anim = timer('ExecutionMode','fixedSpacing','Period',0.033,'BusyMode','drop', ...
    'TimerFcn',@frame,'Name','PlanarArmLabAnimation');
fig.DeleteFcn = @dispose;
left.SelectionChangedFcn = @switchMode;
refresh(); fig.Visible = 'on';

    function slider(key,titleText,limits,step,row)
        at(label(controls,titleText,12,ink),row,1);
        val = label(controls,'',12,ink); val.HorizontalAlignment = 'right';
        val.Text = compose('%g',p.(key)); at(val,row,3);
        ctl = uislider(controls,'Limits',limits,'Value',p.(key),'Tag',key, ...
            'MajorTicks',[],'MinorTicks',[]);
        at(ctl,row,2);
        ctl.ValueChangingFcn = @(~,e)setSetting(key,e.Value,step,val,ctl,false);
        ctl.ValueChangedFcn = @(~,e)setSetting(key,e.Value,step,val,ctl,true);
    end
    function setSetting(key,v,step,val,ctl,commit)
        v = max(ctl.Limits(1),min(ctl.Limits(2),round(v/step)*step));
        p.(key) = v; val.Text = compose('%g',v);
        if commit, ctl.Value = v; end
        if strcmp(key,'radius'), put(pan,g.center+v*unit); end
    end
    function playCycle(~,~)
        if s.phase == "COMPLETE", s = planar.startCycle(g); end
        playing = ~playing;
        if playing, runClock(); else, stop(anim); end
        refresh();
    end
    function resetCycle(~,~)
        stop(anim); playing = false; remainder = 0;
        s = planar.startCycle(g); refresh();
    end
    function switchMode(~,~)
        stop(anim); playing = false; moving = false;
        if left.SelectedTab == pointTab
            q = s.q; adoptPose();
        end
        refresh();
    end
    function adoptPose()
        pts = planar.fk(g,q); goal = pts(2+tool,:);
        xField.Value = goal(1); yField.Value = goal(2);
        manualTrail = goal; notice.Text = 'Choose a target to start a move.';
    end
    function changeTool(~,~)
        stop(anim); moving = false; tool = pickTool.Value;
        adoptPose(); refresh();
    end
    function changeBranch(~,~)
        branch = pickBranch.Value; moveTo([xField.Value yField.Value]);
    end
    function typedTarget(~,~)
        moveTo([xField.Value yField.Value]);
    end
    function randomTarget(~,~)
        a = rand*2*pi;
        r = sqrt(g.inner(tool)^2+rand*(g.outer(tool)^2-g.inner(tool)^2));
        moveTo(r*[cos(a) sin(a)]);
    end
    function plotTarget(~,~)
        if left.SelectedTab == pointTab
            pt = ax.CurrentPoint; moveTo(pt(1,1:2));
        end
    end
    function moveTo(xy)
        [dest,ok] = planar.ik(g,xy,tool,branch);
        stop(anim); moving = false;
        goal = xy; xField.Value = xy(1); yField.Value = xy(2);
        if ~ok
            notice.Text = sprintf('Unreachable at %.2f mm radius. Choose %.2f to %.2f mm from the base.', ...
                hypot(xy(1),xy(2)),g.inner(tool),g.outer(tool));
            notice.FontColor = [0.68 0.20 0.12]; refresh(); return
        end
        startQ = q; travel = atan2(sin(dest-q),cos(dest-q));
        motionTime = 0; moving = true;
        pts = planar.fk(g,q); manualTrail = pts(2+tool,:);
        notice.FontColor = ink; notice.Text = 'Moving to the target in joint space.';
        refresh(); runClock();
    end
    function clearTrace(~,~)
        manualTrail = zeros(0,2); refresh();
    end
    function runClock()
        clockId = tic; start(anim);
    end
    function frame(~,~)
        dt = min(0.05,toc(clockId)); clockId = tic;
        if playing
            remainder = remainder+dt;
            while remainder >= 1/60 && s.phase ~= "COMPLETE"
                s = planar.step(g,p,s,1/60); remainder = remainder-1/60;
            end
            if s.phase == "COMPLETE", playing = false; stop(anim); end
        elseif moving
            motionTime = motionTime+dt;
            t = min(1,motionTime/p.transition);
            q = startQ+travel*t^2*(3-2*t);
            pts = planar.fk(g,q); manualTrail(end+1,:) = pts(2+tool,:);
            if t == 1
                moving = false; stop(anim);
                notice.Text = sprintf('Reached (%.2f, %.2f) mm. FK error %.3g mm.', ...
                    goal(1),goal(2),norm(pts(2+tool,:)-goal));
            end
        end
        refresh();
    end
    function refresh()
        isCycle = left.SelectedTab == cycleTab;
        if isCycle
            active = 1+any(s.phase == ["MOVE_TO_NOZZLE","DISPENSE_WAIT"]);
            angles = s.q; path = s.trail;
            phaseLabel.Text = strrep(char(s.phase),'_',' ');
            elapsed.Text = sprintf('%.2f s',s.elapsed);
            if playing, play.Text = 'Pause';
            elseif s.phase == "COMPLETE", play.Text = 'Replay';
            elseif s.elapsed > 0, play.Text = 'Resume';
            else, play.Text = 'Play'; end
            if s.puddle > 0, put(puddle,g.center+36*sqrt(s.puddle)*unit); end
        else
            active = tool; angles = q; path = manualTrail;
            phaseLabel.Text = 'Point exploration';
            elapsed.Text = char(8212); put(cross,goal);
        end
        pts = planar.fk(g,angles);
        % Offset tool labels to opposite sides of their short connecting link.
        offset = (pts(4,:)-pts(3,:))/g.offset;
        labelXY = pts+[0 -17; 0 17; -16*offset; 16*offset];
        for j = 1:4, pointText(j).Position = [labelXY(j,:) 0]; end
        put(arm1,pts(1:2,:)); put(arm2,pts(2:3,:)); put(tab,pts(3:4,:));
        put(elbow,pts(2,:)); put(spreader,pts(3,:)); put(nozzle,pts(4,:));
        put(ring,pts(3,:)+32*unit); put(pulse,pts(4,:)+14*unit);
        put(trail,path);
        pulse.Visible = isCycle && s.phase == "DISPENSE_WAIT";
        puddle.Visible = isCycle && s.puddle > 0; cross.Visible = ~isCycle;
        band.Vertices = [g.outer(active)*unit;g.inner(active)*unit];
        put(outer,g.outer(active)*unit); put(inner,g.inner(active)*unit);
        band.Visible = envelope.Value; outer.Visible = envelope.Value; inner.Visible = envelope.Value;
        if active == 1, toolLabel.Text = 'S  (spreader)'; else, toolLabel.Text = 'N  (nozzle)'; end
        reachLabel.Text = sprintf('%s reach   %.2f - %.2f mm',toolNames(active),g.inner(active),g.outer(active));
        values(1).Text = sprintf('(%.2f, %.2f) mm',pts(active+2,:));
        values(2).Text = sprintf('%.2f deg',rad2deg(angles(1)));
        values(3).Text = sprintf('%.2f deg',rad2deg(angles(2)));
    end
    function obj = stroke(xy,color,width,style)
        obj = plot(ax,xy(:,1),xy(:,2),'Color',color,'LineWidth',width,'LineStyle',style);
    end
    function obj = mark(xy,symbol,color,sz)
        obj = line(ax,xy(1),xy(2),'Marker',symbol,'MarkerSize',sz,'LineWidth',1.6, ...
            'MarkerFaceColor',paper,'Color',color,'LineStyle','none');
    end
    function dispose(~,~)
        if isvalid(anim), stop(anim); delete(anim); end
    end
    function section(parent,str,row)
        obj = label(parent,str,13,ink); obj.FontWeight = 'bold'; at(obj,row,[1 numel(parent.ColumnWidth)]);
    end
end

function obj = label(parent,str,sz,color)
obj = uilabel(parent,'Text',str,'FontSize',sz,'FontColor',color);
end

function at(obj,row,col)
obj.Layout.Row = row; obj.Layout.Column = col;
end

function put(obj,xy)
set(obj,'XData',xy(:,1),'YData',xy(:,2));
end
