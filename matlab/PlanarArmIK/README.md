# Planar Arm Lab

A native MATLAB kinematics simulator for the two-revolute-joint SCARA dosa mechanism. The shoulder-to-elbow spacing is 228 mm and the elbow-to-spreader spacing is 144 mm. The cyan nozzle sits 50.4 mm from the spreader, perpendicular to the forearm on its clockwise side.

![Completed default spreading cycle in MATLAB](cycle-preview.png)

## Run

Open the MATLAB Project file and select **Launch simulator** in Project Shortcuts. Alternatively, set MATLAB's Current Folder to the folder containing `planarArmLab.m` and run `planarArmLab`. Tested with base MATLAB R2024b on Windows.

- **Dosa cycle** starts at the pan centre with the spreader active. Press **Play** to transfer to the nozzle, dispense, return to the spreader, expand the spiral and close the rim. Pause, resume or reset at any time. The eight sliders retain the HTML reference's defaults, ranges and increments. Reset returns to the initial pose with the selected settings.
- **Explore points** pauses the cycle and starts from its current pose. Click the plot, type X and Y and select **Move to target**, or choose **Random point**. Switch between the spreader and the nozzle or try the other inverse solution. The cross marks the requested point. The trace records the actual tool path during joint interpolation. The two live angles are physical joint angles. On arrival the readout gives the forward-kinematics error in millimetres.
- **Envelope** shows or hides the shaded workspace of the active tool. The inner circle bounds the central hole. The dashed circle marks the pan about (161.22, 161.22) mm. J₁ and J₂ mark the shoulder and elbow. S marks the spreader and N marks the nozzle.

## Model and conventions

Coordinates are in millimetres relative to the shoulder, with +X to the right and +Y up. Positive angles rotate counterclockwise. The shoulder angle is absolute and the elbow angle is relative to link 1. The model uses unrestricted revolute joints. Motor stops, collisions, loads and dynamics require separate physical data.

| Tool centre | Virtual forearm length (mm) | Virtual forearm angle (deg) | Reachable radius (mm) |
| --- | ---: | ---: | ---: |
| Axis 3, spreader | 144.0000 | 0 | 84.0000 to 372.0000 |
| Axis 4, nozzle | 152.5653 | -19.2900 | 75.4347 to 380.5653 |

For a tool with virtual forearm length `b` and orientation offset `phi`, the planar inverse is

```text
c     = (x^2 + y^2 - L1^2 - b^2) / (2 L1 b)
beta  = branch * acos(clamp(c, -1, 1))
q1    = atan2(y, x) - atan2(b sin(beta), L1 + b cos(beta))
q2    = beta - phi
```

The automatic cycle uses the positive branch throughout. The point explorer also offers the negative branch. The reachable annulus is bounded by |L1 - b| and L1 + b. At either boundary the two solutions coincide modulo a revolution. Interactive requests outside the annulus stop the move and report the requested radius. Random sampling is uniform by area within the selected annulus.

The sequence advances at 60 simulation steps per second and renders independently. Transfers use cubic smoothstep in joint space. For the spiral, radius grows as maximum radius times angular progress raised to the pitch factor. Angular speed falls to 15% of base speed at the rim, where the spreader makes one closing revolution. The automatic solver preserves the HTML boundary clamp, including the rounding of the supplied pan centre. The point explorer displays the achieved tool coordinates from independent forward kinematics.

## Reproduce the verification

From the project folder, run

```matlab
results = runtests('tests');
assertSuccess(results)
```

The four tests cover 884 forward/inverse round trips across both tool centres and solution branches, workspace boundaries and unreachable radii, the rigid nozzle orientation, and replay of the original simulator. The 754 rows in `tests/html_reference.csv` were obtained by executing the supplied HTML state machine at 1/60 s with its default slider settings. The regression compares the phase, joint angles, target coordinates, puddle progress, spiral and sweep angles, and trace length on every frame. Numeric comparisons use an absolute tolerance of 1e-9 in the recorded units. The default cycle ends at (305.22, 161.22) mm after 12.57 simulated seconds.

The `+planar` package contains the geometry, forward and inverse kinematics, settings and cycle logic. These functions can be used independently of the interactive window.
