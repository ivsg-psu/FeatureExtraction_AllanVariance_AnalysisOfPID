# FeatureExtraction_AllanVariance_AnalysisOfPID

<p align="center">
  <img src="Images/pi_SystemRep.svg" alt="Block diagram: a PI controller with a windowed integral, the plant, and noise on the measurement" width="800">
</p>

This code simulates a plant under P, PI and windowed PI control, with noise on the measurement, and uses the Allan variance of the error to compare the controllers. A windowed PI controller adds up only the last `m_i` errors instead of all of them; the question the scripts look at is how the length of that window changes the error.

***

## Table of Contents

1. [About the Project](#about-the-project)
2. [Getting Started](#getting-started)
3. [Repo Structure](#repo-structure)
4. [Demos](#demos)
5. [Main Scripts](#main-scripts)
6. [Functions](#functions)
7. [Usage](#usage)
8. [Tests](#tests)
9. [License](#license)
10. [Release notes](#release-notes)
11. [Contact](#contact)

***

## About the Project

**The plant** is first order plus dead time (FOPDT), with gain `A`, time constant `tau` and delay `td`. The scripts turn it into a discrete transfer function with the Tustin transform, at 50 samples per second.

**The controllers** all use `Kp = 0.9*tau/(A*td)`. All except P also use `Ki = 0.3*Kp/td`. They differ in what the integral adds up:

| Controller | Integral of the tracking error | Window length in the scripts |
|---|---|---|
| P | none | `0` |
| Windowed PI | the last `m_i` samples | `m_i`, a power of 2 |
| PI | all samples so far | `1e30`, or `intmax()` in the v3 script |
| Clegg PI | all samples since the error last changed sign | `-1`, only in the v3 script |

**Two errors** are recorded (see the drawing above):

* the *true error* is the reference minus the plant output;
* the *tracking error* is what the controller sees: the reference minus the noisy measurement. In the models this measurement arrives one sample late, which the drawing does not show.

**The comparison** uses the mean squared error over time, the Allan variance (AVAR) of the error over a range of correlation intervals, and the area under that AVAR curve for each window length.

***

## Getting Started

### Requirements

* MATLAB R2025b, the release the code is tested in. It needs R2021a or later.
* For the study's main scripts: Simulink, and the Statistics and Machine Learning Toolbox. The demos need neither.
* An internet connection the first time you run the demo script. It installs two IVSG libraries into a `Utilities` folder: the [Allan variance class library](https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AllanVarianceClassLibrary), listed in `dependencies.json`, and [DebugTools](https://github.com/ivsg-psu/Errata_Tutorials_DebugTools), which the installer needs. After that it also works offline.

### Installation

1. Clone the repo. It holds several large data and figure files, so the download is several hundred MB.

   ```sh
   git clone https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AnalysisOfPID
   ```

2. In MATLAB, run the demo script in the top folder:

   ```matlab
   script_demo_AnalysisOfPID
   ```

   It installs the libraries, puts the repo's folders on the MATLAB path and opens a menu of short demos in its own window. Click a demo, or type its number.

3. To confirm that everything works, run the tests (see [Tests](#tests)).

**Note:** the study's main scripts start with `clearvars`, `close all` and `clc`. Save your work before you run one.

***

## Repo Structure

* `DemoScripts`: the demos that the menu runs. Each has an explanation in `Documents`.
* `Functions`: the study's scripts, the functions, Simulink models and tests, and three saved workspaces (`.mat`).
* `Images`: the study's saved figures, as MATLAB figures (`.fig`) and as `.eps`, and the pictures the documents use.
* `Documents`: explanations of the demos, a table of the saved figures, and notes for the people, and the AI assistant, who maintain the repo.
* `Data`: holds no data, only a note that says so.
* `Installer`: the standard IVSG installer, which the demo script uses.
* `Utilities`: made by the installer; holds the libraries. It is not part of the repo.
* `Archive`: old files kept for the record, not on the path.

In the figure names, the numbers are the noise settings: `RW0p002WN0p0004` stands for a random walk coefficient of 0.002 and a white noise power spectral density of 0.0004. Which script and settings made each figure, and what to know before using one, is in [the saved-figures file](Documents/Documentation_AnalysisOfPID_SavedFigures.md).

***

## Demos

Draft versions. Each takes under half a minute, and plays as panels you can step through.

| Demo | What it shows |
|---|---|
| [compareControllers](Documents/Documentation_AnalysisOfPID_DemoExplanation_compareControllers.md) | P, PI and windowed PI control follow a step; the error each one leaves |
| [slidingIntegral](Documents/Documentation_AnalysisOfPID_DemoExplanation_slidingIntegral.md) | What the integral of a windowed PI controller adds up, as an animation |
| [cleggReset](Documents/Documentation_AnalysisOfPID_DemoExplanation_cleggReset.md) | Clegg PI control: an integral that starts again when the error changes sign |
| [varianceOfError](Documents/Documentation_AnalysisOfPID_DemoExplanation_varianceOfError.md) | The Allan variance of the error compares the controllers when the measurement is noisy |

***

## Main Scripts

These are the study's own scripts. Run `script_demo_AnalysisOfPID` first, so that they are on the path. Run times were measured once on a desktop PC in R2025b.

| Script | What it does | Run time |
|---|---|---|
| `script_AVAR_analyzePI` | P, PI and all window lengths, square input, no noise. Also shows how the AVAR changes with the length of the data. | about 20 s |
| `script_AVAR_resetPI` | Another kind of window: the whole simulation, plant included, starts again after every window. Step input, 100 repeats. As set, it runs PI only; add window lengths to `list_of_window_lengths` to compare. | about 1 min |
| `script_comparePandWindowedPIcontrollers` | P, PI and all window lengths, sinusoid input, white noise and random walk. | about 4 min |
| `script_comparePandWindowedPIcontrollers_v3` | The same comparison with a random on/off (PRBS) input, and with the Clegg PI controller. It takes the AVAR of the *integral* of the error. | about 2 min |

The first three scripts use the model `mdl_FOPDTwithPIcontrolNoiseInput.slx`; the v3 script uses `mdl_FOPDTwithPIcontrolNoiseInput_v4.slx`. The models `_v2` and `_v3` are not used by any script.

The study's scripts use one draw of the random noise. `script_AnalysisOfPID_averageNoiseDraws`, added later, repeats the comparison of the v3 script for 100 draws and averages the results, without Simulink (about 6 min). What it shows is in [the saved-figures file](Documents/Documentation_AnalysisOfPID_SavedFigures.md), section 5.1.

Two short scripts are also there: `script_AVAR_analyzeNoiseIntegral` plots the AVAR of white noise, of a random walk and of their integrals. `script_AVAR_plotErrorAndOutput` plots the results that the v3 script leaves in the workspace, so run that one first.

***

## Functions

`fcn_AnalysisOfPID_simulateLoop` runs the whole control loop in plain MATLAB, without Simulink, and gives the same results as the Simulink models. For example, PI control (`Inf`) of the default plant following a step, plotted in figure 1:

```matlab
[plantOutput, trueError] = fcn_AnalysisOfPID_simulateLoop(ones(3000,1), zeros(3000,1), Inf, FigNum=1);
```

`fcn_AnalysisOfPID_demoPanels`, `fcn_AnalysisOfPID_demoMenu` and `fcn_AnalysisOfPID_demoIcon` play the demos and draw their menu. They come from the IVSG template.

The scripts also use these functions for the Allan variance. The first two come with the installed Allan variance class library; the other two are in this repo.

* `fcn_AVAR_favar`: Allan variance by a fast method, for correlation intervals of 1, 2, 4, 8, ... samples.
* `fcn_AVAR_checkInputsToFunctions`: checks the inputs of the other three.
* `fcn_AVAR_generateWhiteNoise`: white noise with a given power spectral density.
* `fcn_AVAR_generateRandomWalk`: a random walk with a given coefficient.

For the inputs and outputs of any function, type for example:

```matlab
help fcn_AVAR_favar
```

***

## Usage

The settings are at the top of each script. To try another case, change them and run the script again:

```matlab
flag_input = 4;                    % 0 zero, 1 random walk, 2 square, 3 sinusoid, 4 PRBS, 5 step
flag_noise = 2;                    % 0 none, 1 white noise, 2 white noise and random walk
power_spectral_density  = 0.0004;  % white noise [unit^2 s]
random_walk_coefficient = 0.02;    % random walk [unit/sqrt(s)]
number_of_time_steps    = 2^12;    % keep this a power of 2; fewer steps run faster
```

The scripts do not save anything. Save a figure by hand if you want to keep it.

***

## Tests

After `script_demo_AnalysisOfPID` has set the path,

```matlab
script_testAll_AnalysisOfPID
```

runs all test scripts, one after the other, and ends with a line that says how many passed:

* `script_test_fcn_AnalysisOfPID_...` test the functions of this repo, one script each.
* `script_test_AnalysisOfPID_models` compares the two Simulink models that are used with the same control loop written in plain MATLAB, checks the steady error of P and PI control, and checks that one simulation does not affect the next.
* `script_test_AnalysisOfPID_mainScripts` runs a short copy of each main script and checks its results.

***

## License

Distributed under the MIT License. See `LICENSE` for more information.

***

## Release notes

No release has been made yet. The changes for the first one are listed in the revision history of `script_demo_AnalysisOfPID.m`.

***

## Contact

Sean Brennan - sbrennan@psu.edu

The scripts and functions were written by Satya Prasad.

Project Link: [https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AnalysisOfPID](https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AnalysisOfPID)
