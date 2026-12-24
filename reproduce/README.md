# Repeating the flights of the paper

**Paper:** A Pixel-Based Image Processing Algorithm for Autonomous Path Following UAV

**Software:** MATLAB, Simulink, Stateflow and Simulink 3D Animation R2024b, with the Simulink Support Package for Parrot Minidrones.

```matlab
cd reproduce
r = reproduce_flight(1);                        % Track 1, method of the paper
r = reproduce_flight(3, 'noise', 5);            % camera noise
r = reproduce_flight(3, 'color', [0 0 1]);       % blue path
r = reproduce_flight(3, 'method', 'original');  % earlier colour detection
```

| Track in the paper | File |
|---|---|
| 1 | `Tracks/test05.csv` |
| 2 | `Tracks/test04.csv` |
| 3 | `Tracks/test01.csv` |
| 4 | `Tracks/test31.csv` |

`fig3.m` builds the colour detection of Fig. 03 (Eqs. 1 to 3). `TAU` is the tolerance and `TLAT` the time after which the path colour is kept. `offl.m` is the comparison with the Hough transform; it needs flights saved with camera images.

The first run changes the two Simulink models in this folder: it adds the colour detection, signal loggers and parameters.

Licence: GPL-3.0 (see `LICENSE`).
