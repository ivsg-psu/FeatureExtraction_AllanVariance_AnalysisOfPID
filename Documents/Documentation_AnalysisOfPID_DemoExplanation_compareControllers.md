# Demo: how P, PI and windowed PI control follow a step

*Script `DemoScripts/script_demo_AnalysisOfPID_compareControllers.m`; it shows `fcn_AnalysisOfPID_simulateLoop`. Demo 1 of `script_demo_AnalysisOfPID`. **Draft, not yet seen by Sean Brennan (2026-12-25).***

## How to run it

After `script_demo_AnalysisOfPID` has run once (it sets the path), type:
```matlab
script_demo_AnalysisOfPID_compareControllers
```
To open it at panel 5, the first windowed PI controller:
```matlab
demoStartPanel = 5; script_demo_AnalysisOfPID_compareControllers
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 7 | The goal: the output should follow a step from 0 to 1 | The dashed line |
| 2 of 7 | The setup: the plant's gain, time constant and delay | There is no noise in this demo |
| 3 of 7 | P control | It stops short of 1: an error of 0.194 stays |
| 4 of 7 | PI control | The error goes to zero |
| 5 of 7 | Windowed PI control, 16 samples (0.3 s) | It lies between P and PI: 0.173 stays |
| 6 of 7 | Windowed PI control, 64 samples (1.3 s) | Less error stays, 0.131, but the output swings for longer |
| 7 of 7 | The summary, with the four errors in a box | A window trades the lasting error against the time the output keeps swinging |

## The idea

A P controller acts on the present error only. To hold the output at 1 the plant needs a steady input, and a P controller gives one only while there is an error. So some error must stay.

A PI controller also adds up all past errors. That sum can hold the input with no error left. A windowed PI controller adds up only the last `m` errors. Once these are all equal, their sum is `m` times the error, and the error that stays is

`1/(1 + Kp + Ki*m*h)`

for a plant of gain 1, where `h` is the time between samples (0.02 s). With `m = 0` this is P control, and as `m` grows it goes to zero, as in PI control.

```matlab
referenceInput = ones(2001,1);   % a step to 1, 40 s long
noNoise = zeros(2001,1);
plantOutput = fcn_AnalysisOfPID_simulateLoop(referenceInput, noNoise, 64); % a window of 64 samples
```

## The last panel

![The last panel of the demo: the step, and the output under P, windowed PI and PI control, with the error each one leaves](../Images/DemoExplanation_compareControllers_lastPanel.png)

## Try this

- Change `windowLengths` to `[64 256]`: the window of 256 samples is still swinging after 40 s, so its error there (0.054) is not yet the one the formula gives (0.067).
- Then change `endTime` to 200, to see it settle.

## Where it is tested

`Functions/script_test_fcn_AnalysisOfPID_simulateLoop.m` checks the formula above for three windows, and `Functions/script_test_AnalysisOfPID_models.m` compares the function with the Simulink models.
