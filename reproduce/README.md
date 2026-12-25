# Repeating the flights of the paper

**Paper:** A Pixel-Based Image Processing Algorithm for Autonomous Path Following UAV

**Software:** MATLAB, Simulink, Stateflow and Simulink 3D Animation R2024b, with the Simulink Support Package for Parrot Minidrones. The Hough line method also needs the Image Processing Toolbox.

## Proposed method

```matlab
cd reproduce
r = reproduce_flight(1);                        % Track 1, method of the paper
r = reproduce_flight(3, 'noise', 5);            % camera noise
r = reproduce_flight(3, 'width', 0.06);         % 6 cm wide path
r = reproduce_flight(3, 'color', [0 0 1]);      % blue path
r = reproduce_flight(3, 'forward', 0.002);      % other step size
r = reproduce_flight(3, 'method', 'original');  % earlier colour detection
```

| Track in the paper | File |
|---|---|
| 1 | `Tracks/test05.csv` |
| 2 | `Tracks/test04.csv` |
| 3 | `Tracks/test01.csv` |
| 4 | `Tracks/test31.csv` |

`fig3.m` builds the colour detection of Fig. 3 (Eqs. 1 to 3). `TAU` is the tolerance and `TLAT` the time after which the path colour is kept. `offl.m` checks the tolerance on recorded images; it needs flights saved with camera images.

The first run changes the two Simulink models in this folder: it adds the colour detection, signal loggers and parameters.

## Comparison with five other steering methods

```matlab
r = compare_flight('pursuit', 4);               % pure pursuit on Track 4
r = compare_flight('mpc', 3, 'noise', 10);      % MPC with camera noise
r = compare_flight('hough', 3, 'yaw', 45);      % Hough line, start heading 45 degrees
```

All methods use the same binary image, forward speed, take-off, corners and landing. Only the steering along a segment and the test for a path ahead differ.

| Name | Method | `'gain'` in the paper |
|---|---|---|
| `hough` | Hough line, proportional to angle and offset | `[2 3 0]` |
| `centroid` | Mean column of the top 20 rows, PD | `[1 1 0]` |
| `pursuit` | Pure pursuit; the first value is the look-ahead distance in metres | `[0.25 1 0]` |
| `stanley` | Stanley law on a least-squares line | `[2 0.5 0]` |
| `mpc` | Linear MPC, ten steps of 0.2 s, on the same line; the values are weights | `[0.05 0.003 0]` |

These are basic forms of the methods, written for this comparison.

- `cmp_ctrl.m` contains the five methods, and `cmpfront.m` puts them into the model. This is done in a copy of the project (`wk_compare`), so the project itself is not changed by the comparison.
- `comparison_results.csv` lists every flight of the comparison in TABLES VII and VIII. A flight has landed if it ends within 10 cm of the centre of the marker. Flights are stopped after 160 s.
- `tune_gains.m` repeats the grid search for the gains in a simplified model (`kin.m`). Three candidates per method were then flown on Track 3, and the best was kept.
- In the rows "gains halved" and "gains doubled", the look-ahead distance is changed for pure pursuit, and both weights for MPC.

One flight takes about one to three minutes on a laptop.

## Computing time

```matlab
cd reproduce/timing
measure_time('C:\msys64\ucrt64\bin\gcc.exe')    % path of gcc, or no argument if gcc is on the system path
```

This generates C code of the steering step of each method and of the colour detection, compiles it and runs it on 149 camera images from the simulation (`frames.mat`). `ct_law.m` contains the same methods as `cmp_ctrl.m`, written with loops for the C code. It needs Windows, MATLAB Coder, the Image Processing Toolbox and gcc. The times depend on the computer, so only their ratios can be compared with TABLE VI.

Licence: GPL-3.0 (see `LICENSE`).
