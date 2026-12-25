# Demo: compare controllers by the Allan variance of their error

*Script `DemoScripts/script_demo_AnalysisOfPID_varianceOfError.m`; it shows `fcn_AnalysisOfPID_simulateLoop` with `fcn_AVAR_favar`. Demo 4 of `script_demo_AnalysisOfPID`. It is a short form of the study's `script_comparePandWindowedPIcontrollers_v3`. **Draft, not yet seen by Sean Brennan (2026-12-25).***

## How to run it

After `script_demo_AnalysisOfPID` has run once (it sets the path), type:
```matlab
script_demo_AnalysisOfPID_varianceOfError
```
To open it at panel 5, the area for every window:
```matlab
demoStartPanel = 5; script_demo_AnalysisOfPID_varianceOfError
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: how much past error to add up when the measurement is noisy | The noise |
| 2 of 6 | The setup: white noise plus a random walk | The random walk drifts slowly |
| 3 of 6 | The last minute of the output under P, PI and windowed PI control (512 samples) | P control stays too low; PI control follows the drift of the noise |
| 4 of 6 | The Allan variance of the integral of the error | Lower is better |
| 5 of 6 | The area under such a curve, for every window length | It is smallest for a window of 512 samples |
| 6 of 6 | The same for two other noises of the same size | The best is now 2048 samples, and PI control |

## The idea

The controller cannot tell noise from output. The random walk in the measurement drifts, and a controller that adds up every error follows the drift faithfully. A P controller follows it less, but leaves a lasting error. A window in between can do better than both.

The study's measure has three steps: add up the true error over time, take the Allan variance of that sum for many intervals, and take the area under that curve.

```matlab
[plantOutput, trueError] = fcn_AnalysisOfPID_simulateLoop(referenceInput, measurementNoise, 512);
allanVariance = fcn_AVAR_favar([0.02*cumsum(trueError); 0], correlationIntervals);
areaOfVariance = 0.5*sum(allanVariance(1:end-1) + allanVariance(2:end));
```

**One noise is not enough.** The best window changes from noise to noise, since each random walk drifts in its own way. It does so in the study at full length too: see `Documentation_AnalysisOfPID_SavedFigures.md`, section 5.

## The last panel

![The last panel of the demo: the area under the Allan variance against the window length, for three noises, each with its smallest value at another window](../Images/DemoExplanation_varianceOfError_lastPanel.png)

## Try this

- Change `noiseSeeds` to three other whole numbers: three other noises.
- Change `randomWalkCoefficient` to `0.01`: the random walk is stronger, and short windows do better more often.

## Where it is tested

`Functions/script_test_AnalysisOfPID_mainScripts.m` runs the study's script in a short form. `fcn_AVAR_favar` is tested in its own repo, AllanVarianceClassLibrary.
