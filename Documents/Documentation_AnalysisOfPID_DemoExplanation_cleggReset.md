# Demo: Clegg PI control, an integral that starts again

*Script `DemoScripts/script_demo_AnalysisOfPID_cleggReset.m`; it shows `fcn_AnalysisOfPID_simulateLoop` with a window of `-1`. Demo 3 of `script_demo_AnalysisOfPID`. **Draft, not yet seen by Sean Brennan (2026-12-25).***

## How to run it

After `script_demo_AnalysisOfPID` has run once (it sets the path), type:
```matlab
script_demo_AnalysisOfPID_cleggReset
```
To open it at panel 5, the two integrals:
```matlab
demoStartPanel = 5; script_demo_AnalysisOfPID_cleggReset
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: what changes when the integral is dropped at each change of the error's sign | The step to follow |
| 2 of 6 | The setup: the plant's gain, time constant and delay | There is no noise |
| 3 of 6 | Plain PI control | It rises past 1 by 0.43, and is within 5% of 1 after 4.3 s |
| 4 of 6 | Clegg PI control | It rises a little less, 0.40, but needs 7.6 s |
| 5 of 6 | The integral inside each controller | The Clegg integral drops to zero, then builds up again |
| 6 of 6 | The summary, with the numbers in a box | A small gain in the first rise, a loss in the time to settle |

## The idea

When the output rises past the reference, the error changes sign, but the integral of a PI controller still holds what it added up before. It keeps pushing the output up until enough error of the other sign has been added. A Clegg integrator drops what it holds at that moment, so it pushes less.

The cost: to hold its output at 1, this plant needs a steady input. PI control keeps that input in its integral. Clegg PI control loses it at each reset and must build it up again, so the output falls back first.

```matlab
referenceInput = ones(2001,1);   % a step to 1, 40 s long
noNoise = zeros(2001,1);
plantOutput = fcn_AnalysisOfPID_simulateLoop(referenceInput, noNoise, -1); % -1 is Clegg PI control
```

## The last panel

![The last panel of the demo: the output under PI and Clegg PI control after a step, with the rise past 1 and the time to settle of each](../Images/DemoExplanation_cleggReset_lastPanel.png)

## Try this

- In the script, change the noise from `zeros` to `0.05*randn` of the same size: with noise the error changes sign often, and the Clegg integral has little time to build up.

## Where it is tested

`Functions/script_test_fcn_AnalysisOfPID_simulateLoop.m` checks that the integral is zero at every change of sign, and `Functions/script_test_AnalysisOfPID_models.m` compares the function with the Simulink model.
