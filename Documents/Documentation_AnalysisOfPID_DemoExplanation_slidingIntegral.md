# Demo: what the integral of a windowed PI controller adds up

*Script `DemoScripts/script_demo_AnalysisOfPID_slidingIntegral.m`; it shows `fcn_AnalysisOfPID_simulateLoop`. Demo 2 of `script_demo_AnalysisOfPID`. Panel 5 is an animation. **Draft, not yet seen by Sean Brennan (2026-12-25).***

## How to run it

After `script_demo_AnalysisOfPID` has run once (it sets the path), type:
```matlab
script_demo_AnalysisOfPID_slidingIntegral
```
To open it at the animation, panel 5:
```matlab
demoStartPanel = 5; script_demo_AnalysisOfPID_slidingIntegral
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 7 | The goal: which errors the controller remembers | Empty axes |
| 2 of 7 | The setup: a reference of 1, then 0 from 20 s, and the output | The controller remembers 2.6 s (128 samples) |
| 3 of 7 | The tracking error, which is what the controller sees | It jumps when the reference changes |
| 4 of 7 | One moment, 4 s: the errors in the window are shaded | The integral is the shaded area; below zero it counts as negative |
| 5 of 7 (81 steps) | The window sliding along with time | The blue tick on the progress bar jumps to the change of the reference |
| 6 of 7 | The integral over time, for the window and for PI control | The window's integral keeps swinging |
| 7 of 7 | The summary | Just before the change, the full integral is 0.52 and the windowed one 0.27 |

## The idea

The integral of a PI controller is the area between the error and zero, from the start until now. A windowed PI controller counts only the area of the last few seconds: errors enter the window at its right edge and leave it at its left edge.

This is why some error must stay under windowed PI control: once the window holds only small errors, its area is small too, and it can no longer hold the output up. The full integral stays at 0.52 with no error left to add.

```matlab
timeValues = (0:0.02:40)';
referenceInput = double(timeValues < 20);
noNoise = zeros(size(timeValues));
[plantOutput, trueError, trackingError, integralValues] = ...
    fcn_AnalysisOfPID_simulateLoop(referenceInput, noNoise, 128); % a window of 128 samples
```

## The last panel

![The last panel of the demo: the integral over time under PI control, which settles, and under windowed PI control, which keeps swinging](../Images/DemoExplanation_slidingIntegral_lastPanel.png)

## Try this

- Change `windowLength` to 32: the window's integral stays small, and the output stays further from 1.
- Change `frameStepTime` to 0.25: the animation takes smaller steps, and lasts twice as long.

## Where it is tested

`Functions/script_test_fcn_AnalysisOfPID_simulateLoop.m` checks that the integral covers exactly the errors in the window.
