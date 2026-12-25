# AnalysisOfPID   (project code PIDAN)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-24. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: 🎯 AnalysisOfPID**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: 🎯 AnalysisOfPID·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-24)

## Git
- GitHub: ivsg-psu/FeatureExtraction_AllanVariance_AnalysisOfPID
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) No `LargeData/` folder yet. 18 files over 20 MB were already in git and stay (D002; list in `Documents/Claude/style_exceptions.md`).

## Purpose
Simulation study of P, PI and windowed PI controllers on a FOPDT plant (parameters `A`, `tau`, `td`) with white noise and random walk on the measurement. The controllers are compared by mean squared error and by the Allan variance (AVAR) of the error, and by the area under the AVAR curve, over a range of integral window lengths. Written by Satya Prasad. (from Functions/script_comparePandWindowedPIcontrollers.m)
- Who uses it now: waiting on Sean (Q005).
- State: all four main scripts run to their end in R2025b (run 2026-12-24); for people, see `README.md`.

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_AnalysisOfPID`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_AnalysisOfPID_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
Run `script_demo_AnalysisOfPID` first: it sets the path. Run hidden, in a separate MATLAB (skill `matlab-from-claude` §4). Before a run over 5 minutes, read `Documents/Claude/long_runs.md` and add a row.
- Demo: `script_demo_AnalysisOfPID` (IVSG template v1.10) opens a menu of the demos in `DemoScripts/`; in a hidden run the menu is skipped.
- Tests: `script_testAll_AnalysisOfPID` runs all test scripts, listed in its EDIT HERE line. After a change to a main script, `script_test_AnalysisOfPID_mainScripts` (about 45 s) is enough.
- The control loop without Simulink: `fcn_AnalysisOfPID_simulateLoop`, equal to the models and much faster (2^18 samples in about 0.02 s). Use it for any large search.
- The four main scripts, with measured times:
  - `script_comparePandWindowedPIcontrollers` (213 s): sinusoid input, 20 simulations of 2^18 steps, model `mdl_FOPDTwithPIcontrolNoiseInput` (from its settings)
  - `script_comparePandWindowedPIcontrollers_v3` (115 s): PRBS input, 19 simulations of 2^18 steps, adds a "Clegg" case, model `..._v4` (from its settings)
  - `script_AVAR_analyzePI` (21 s) and `script_AVAR_resetPI` (49 s)
- Short scripts: `script_AVAR_analyzeNoiseIntegral` (1 s, no Simulink): AVAR of the noises and of their integrals. `script_AVAR_plotErrorAndOutput`: plots what the v3 script leaves in the workspace, so only after it.
- `script_AnalysisOfPID_averageNoiseDraws` (366 s, no Simulink): the v3 comparison averaged over 100 draws of the noise (D006).
- Rebuild or batch command: none (from the file list).
- Needs Simulink (`sim`, the `.slx` files) and the Statistics and Machine Learning Toolbox (`normrnd`, Functions/fcn_AVAR_generateWhiteNoise.m:110).

## Layout (only what differs from the profile's standard)
- `Functions/`: 2 `fcn_AVAR_` functions (the noises), 4 main scripts, 2 short scripts, 4 `fcn_AnalysisOfPID_` functions with their tests, 2 more test scripts and the runner, 4 versions of the Simulink model, 3 `.mat` files of 74 to 76 MB (from the file list and git log --stat)
- `Images/`: saved figures as `.fig` and `.eps`, plus the system drawing `pi_SystemRep` (from the file list)
- `Data/`: no data, only a readme that says so
- `Utilities/` (git-ignored): made by `script_demo_AnalysisOfPID`, which installs what `dependencies.json` lists (AllanVarianceClassLibrary) and DebugTools (D005)
- `Archive/`: two old copies of library functions; never on the path, since a copy would hide the library's

## Single sources ("one list in one place")
- Shared `fcn_AVAR_` functions: their home is AllanVarianceClassLibrary (D002), installed in `Utilities/` (D005; AVAR_2026_12_25b on 2026-12-25). The library does not have `fcn_AVAR_generateWhiteNoise` and `fcn_AVAR_generateRandomWalk`, so those stay here. Fix shared ones there, never here.
- Input types the functions accept: `fcn_AVAR_checkInputsToFunctions`, in the installed library (from its header)
- Plant, noise and run settings: at the top of each script, repeated in all four, no shared list (from the scripts)

## Conventions for this repo
- Units: time in seconds, sampling 50 Hz; signals in a generic "unit"; power spectral density in unit^2 s, random walk coefficient in unit/sqrt(s) (from the settings in Functions/script_comparePandWindowedPIcontrollers.m). No spatial axes.
- Correlation intervals and integral windows are counted in samples, not seconds (from the axis labels, same file)
- Window length codes: 0 = P control; 1e30 = plain PI (`intmax()` in v3); -1 = Clegg in v3 (from `list_of_window_lengths` in each script)
- `fcn_AVAR_favar` takes 2^p+1 points; the scripts append one 0 to a 2^p error signal to get there (from fcn_AVAR_favar.m:13 and its calls)
- Figure names carry the settings: `RW0p002WN0p0004` = random walk coefficient 0.002, white noise density 0.0004 (checked: `Documents/Documentation_AnalysisOfPID_SavedFigures.md`)

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- AllanVarianceClassLibrary: home of the shared `fcn_AVAR_` functions, installed here (D002, D005). Its own repo folder is not read from here: it is not an approved folder in `CLAUDE.local.md`.
- FeatureExtraction_DataClean_BreakDataIntoLaps: this repo began as a copy of it; its code was removed 2024-05-19 (from git log, 503f08e), its README replaced 2026-12-25 (W001).

## Glossary
- FOPDT: first order plus dead time, a plant with gain `A`, time constant `tau`, delay `td` (the letters from the scripts; the wording is Claude's, UNCONFIRMED)
- Windowed PI, `W_PI`, `m_i`: PI control whose integral covers a limited window of `m_i` samples (from the plot labels and Images/pi_SystemRep)
- True error (`FOPDT_PIerror`): reference minus plant output. Tracking error (`FOPDT_PITerror`): reference minus the noisy measurement of the sample before (from the Simulink models; checked by script_test_AnalysisOfPID_models)
- Clegg PI: the integral restarts when the tracking error changes sign (from the code in model `_v4`)
- AVAR, FAVAR: Allan variance, and the fast way to compute it for windows of 2^p samples (from fcn_AVAR_favar.m:4-7)
- PRBS: the random on/off reference input, `flag_input = 4` (from the main scripts); in the v3 script one hold is far too long (B001)

## Gotchas
- Every main script starts with `clearvars`, `close all`, `clc`: never run one in Sean's own MATLAB (from the top of each).
- The models read all their variables from the base workspace, `time_period` too, whatever the input type: a missing one stops the first simulation (W003).
- "Window" means two things: in `script_AVAR_resetPI` the whole simulation, plant included, starts again after each window; in the other scripts only the integral is windowed (from its simulation loop and the models' code).
- The test of the main scripts changes settings by exact text (`flag_input = 5;`): after editing a settings line, run it.
- No main script or function saves, deletes or downloads files (from a search); the tests write only to the temporary folder. `sim` leaves Simulink cache files in the current folder; `.gitignore` covers `slprj/` and `*.slxc`.
- Before using a saved figure, read `Documents/Documentation_AnalysisOfPID_SavedFigures.md`, section 3: three have a legend that names the wrong window, and older ones used another P gain or another measure.
- The best window depends on the noise that was drawn; the study uses one draw (same file, section 5; averages of 100 draws in 5.1).