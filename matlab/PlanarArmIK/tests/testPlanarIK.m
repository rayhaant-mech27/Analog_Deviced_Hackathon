function tests = testPlanarIK()
%TESTPLANARIK Run from the project root with runtests('tests').
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
end

function testRoundTrip(testCase)
g = planar.geometry();
for tool = 1:2
    for branch = [-1 1]
        for radius = linspace(g.inner(tool),g.outer(tool),13)
            for angle = linspace(-pi,pi,17)
                xy = radius*[cos(angle) sin(angle)];
                [q,ok] = planar.ik(g,xy,tool,branch);
                pt = planar.fk(g,q);
                verifyTrue(testCase,ok);
                verifyEqual(testCase,pt(2+tool,:),xy,'AbsTol',1e-9);
            end
        end
    end
end
end

function testEnvelopes(testCase)
g = planar.geometry();
verifyEqual(testCase,[g.inner(1) g.outer(1)],[84 372]);
for tool = 1:2
    for radius = [0 g.inner(tool)-0.001 g.outer(tool)+0.001]
        [~,ok] = planar.ik(g,[0 -radius],tool,1);
        verifyFalse(testCase,ok);
    end
end
end

function testNozzleOrientation(testCase)
g = planar.geometry();
for q2 = [-2.4 0 1.5 pi]
    pts = planar.fk(g,[0.8 q2]); segments = diff(pts);
    verifyEqual(testCase,vecnorm(segments,2,2),[228;144;50.4],'AbsTol',1e-10);
    verifyEqual(testCase,segments(3,:),50.4/144*segments(2,[2 1]).*[1 -1],'AbsTol',1e-10);
end
end

function testReferenceCycle(testCase)
% Each CSV row is one 1/60 s update of the original HTML/JavaScript.
file = fullfile(fileparts(mfilename('fullpath')),'html_reference.csv');
ref = readtable(file,'TextType','string');
g = planar.geometry(); p = planar.settings(); s = planar.startCycle(g);
observed = zeros(height(ref),8);
phase = strings(height(ref),1);
for k = 1:height(ref)
    s = planar.step(g,p,s,1/60);
    phase(k) = s.phase;
    observed(k,:) = [s.q s.target s.puddle s.theta s.sweep size(s.trail,1)];
end
verifyEqual(testCase,phase,ref.phase);
verifyEqual(testCase,observed,ref{:,3:end},'AbsTol',1e-9);
verifyEqual(testCase,s.phase,"COMPLETE");
verifyEqual(testCase,planar.step(g,p,s,0.05),s);
end
