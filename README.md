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
4. [Main Scripts](#main-scripts)
5. [Functions](#functions)
6. [Usage](#usage)
7. [Tests](#tests)
8. [License](#license)
9. [Contact](#contact)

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

* MATLAB with Simulink and the Statistics and Machine Learning Toolbox. The code was last tested in R2025b.
* No other IVSG library. The Allan variance functions it needs are included.

### Installation

1. Clone the repo. It holds several large data and figure files, so the download is several hundred MB.

   ```sh
   git clone https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AnalysisOfPID
   ```

2. In MATLAB, make the `Functions` folder the current folder.

3. Confirm that it works:

   ```matlab
   script_testAll_AnalysisOfPID
   ```

   It takes about a minute and ends with `2 of 2 test scripts passed`.

**Note:** the main scripts start with `clearvars`, `close all` and `clc`. Save your work before you run one.

***

## Repo Structure

* `Functions`: the scripts, functions, Simulink models and tests, and three saved workspaces (`.mat`).
* `Images`: saved figures, as MATLAB figures (`.fig`) and as `.eps`. Eight more are in the top folder.
* `Data`: empty except for a template.
* `Documents`: notes for the people, and the AI assistant, who maintain the repo.

In the figure names, the numbers are the noise settings: `RW0p002WN0p0004` stands for a random walk coefficient of 0.002 and a white noise power spectral density of 0.0004.

***

## Main Scripts

Run times were measured once on a desktop PC in R2025b.

| Script | What it does | Run time |
|---|---|---|
| `script_AVAR_analyzePI` | P, PI and all window lengths, square input, no noise. Also shows how the AVAR changes with the length of the data. | about 20 s |
| `script_AVAR_resetPI` | Another kind of window: the whole simulation, plant included, starts again after every window. Step input, 100 repeats. As set, it runs PI only; add window lengths to `list_of_window_lengths` to compare. | about 1 min |
| `script_comparePandWindowedPIcontrollers` | P, PI and all window lengths, sinusoid input, white noise and random walk. | about 4 min |
| `script_comparePandWindowedPIcontrollers_v3` | The same comparison with a random on/off (PRBS) input, and with the Clegg PI controller. It takes the AVAR of the *integral* of the error. | about 2 min |

The first three scripts use the model `mdl_FOPDTwithPIcontrolNoiseInput.slx`; the v3 script uses `mdl_FOPDTwithPIcontrolNoiseInput_v4.slx`. The models `_v2` and `_v3` are not used by any script.

Two short scripts are also there: `Untitlednew.m` plots the AVAR of white noise, of a random walk and of their integrals. `Untitled.m` plots the results that the v3 script leaves in the workspace, so run that one first.

***

## Functions

These four functions are copies. Their home is the Allan variance class library, where they are maintained and tested.

* `fcn_AVAR_favar`: Allan variance by a fast method, for correlation intervals of 1, 2, 4, 8, ... samples.
* `fcn_AVAR_generateWhiteNoise`: white noise with a given power spectral density.
* `fcn_AVAR_generateRandomWalk`: a random walk with a given coefficient.
* `fcn_AVAR_checkInputsToFunctions`: checks the inputs of the other three.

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

The plots in `script_comparePandWindowedPIcontrollers` need `flag_noise = 2`.

The scripts do not save anything. Save a figure by hand if you want to keep it.

***

## Tests

```matlab
script_testAll_AnalysisOfPID
```

runs both test scripts:

* `script_test_AnalysisOfPID_models` compares the two Simulink models that are used with the same control loop written in plain MATLAB, checks the steady error of P and PI control, and checks that one simulation does not affect the next.
* `script_test_AnalysisOfPID_mainScripts` runs a short copy of each main script and checks its results.

***

## License

Distributed under the MIT License. See `LICENSE` for more information.

***

## Contact

Sean Brennan - sbrennan@psu.edu

The scripts and functions were written by Satya Prasad.

Project Link: [https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AnalysisOfPID](https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AnalysisOfPID)
