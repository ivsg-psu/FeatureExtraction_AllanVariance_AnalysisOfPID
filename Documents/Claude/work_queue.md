# Work queue: AnalysisOfPID   (updated 2026-12-25)
Next IDs: Q011 · S001 · W011 · D005 · T002 · B003 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Confirmed by Sean, 2026-12-24 (D003).*
- **G1 The controller comparison is correct and each saved figure can be made again from a script, for whoever publishes or builds on it.** Done when: every kept script runs to its end, and each figure names the script and settings that make it.
- **G2 A new reader can learn from the README what this repo does and run it.** Done when: the README describes this repo and its commands work after a fresh clone.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **AVAR, FAVAR**: Allan variance, and the fast way to compute it.
- **Windowed PI**: PI control whose integral covers only a limited window of past samples.
- **Clegg**: the fourth controller case in the v3 script: its integral restarts when the error changes sign.
- **compare script**: `Functions/script_comparePandWindowedPIcontrollers.m`.
- **v3 script**: `Functions/script_comparePandWindowedPIcontrollers_v3.m`, the longest of the four main scripts.
- **saved-figures file**: `Documents/Documentation_AnalysisOfPID_SavedFigures.md`, which says what made each saved figure.
- **BreakDataIntoLaps**: the IVSG repo this one was copied from in 2023.

## Priorities
*As of: 2026-12-25 01:00*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md. The order below is Claude's proposal.*

### #1 The four draft demos are clear to watch
*Written in the unattended night of 2026-12-25. Claude checked every panel's numbers and pictures; how they look and read on screen is Sean's to judge. This card is test T001.*
- **Status:** Now
- **Goal:** G2
- **What:** Watch the four demos from the menu: pace, wording, colors, and whether each summary says what you saw.
- **Why:** They are the first thing a new reader sees of this repo, and nobody has seen them on a screen yet.
- **How:** Run `script_demo_AnalysisOfPID` and press Enter for each demo in turn.
- **Then:** Claude changes what Sean marks and takes the "draft" notes out.
- **Next by:** Sean
- **Next:** Watch the four demos (T001).
- **Sean's part:** Light: 5 minutes
- **Duration:** Claude 20 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-25 01:00
- **ID:** T001

### #2 The Allan variance library is installed, not copied
*The two functions the library has are now its released files (AVAR_2026_12_25), copied from a local folder; the numbers did not change. What is left is to install the library in place of the copies. Claude did not download it, since Sean's OK came only through another session.*
- **Status:** Waiting
- **Goal:** G1
- **What:** List AllanVarianceClassLibrary in `dependencies.json`, install it, and move the two copies, `fcn_AVAR_favar` and `fcn_AVAR_checkInputsToFunctions`, to `Archive/`, off the path.
- **Why:** An installed library moves along with its releases; copies must be replaced by hand each time.
- **How:** The library is at `https://github.com/ivsg-psu/FeatureExtraction_AllanVariance_AllanVarianceClassLibrary`, functions in `Functions`. A second release, AVAR_2026_12_25b, came out on 2026-12-25 (reported by the Kit); the installer brings the newest one, so compare its values with the copies again. The demo script installs what `dependencies.json` lists. The tests here then run with the library's versions.
- **Then:** The two noise functions are compared with the library's `synthesize` functions.
- **Next by:** Sean
- **Next:** Answer Q010.
- **Sean's part:** Light: one answer
- **Duration:** Claude 20 min, Sean 1 min
- **Can start:** after Q010
- **Waits on:** Q010
- **As of:** 2026-12-25 01:00
- **ID:** W004

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q010** May Claude let the IVSG installer download two released libraries into `Utilities/` of AnalysisOfPID: AllanVarianceClassLibrary (AVAR_2026_12_25) and DebugTools, which it brings along? (A) Yes: the two copied functions here are then replaced by the library's. (B) No: copy the two function files from a local folder instead. (C) Leave the copies as they are. *(2026-12-25 01:11: the copying of B is done in the meantime, which changes nothing for A.)*
- **Q009** Should the study's search for the best window be repeated with many draws of the noise? With 20 other draws, the window marked in the figures was best in 2, 0 and 2 of them, and plain PI control in 10 of 20 each time (saved-figures file, section 5). (A) Yes: Claude adds a new script that averages over draws, and leaves the study's scripts alone. (B) No: the note in that file is enough.
- **Q008** What should be done about saved figures that can mislead: three whose legend names the wrong window, and older ones with another P gain or measure (saved-figures file, section 3)? (A) Leave them as the record, with that file as the explanation, and make corrected ones only for a new paper or talk. (B) Make corrected versions of all of them now, beside the old ones. (C) Make nothing new.
- **Q007** Should Claude correct the random on/off (PRBS) input in the v3 script? One of its holds is 50 s long, though the script asks for 5 to 20 s (B001). All 22 saved PRBS figures at full length were made with this input. (A) No: keep it, with a comment in the script, so that the saved figures can still be made again. (B) Yes: new figures will differ from the saved ones.
- **Q006** Which window lengths should `script_AVAR_resetPI.m` compare? As committed by its author it runs PI only, so its figures show one curve. (A) P, 1024, 4096 samples and PI, which shows all three kinds; about 5 min instead of 1 (a guess from the number of steps). (B) PI only, as now. (C) Other lengths, which Sean gives.
- **Q005** Who uses AnalysisOfPID now? (A) Nobody in particular: it is kept as the record of Satya Prasad's study. (B) IVSG students or staff: Sean names them. (C) People outside IVSG too.

### Tests to run
*T-step ranges and the design file they are in.*
- T001: the four demos (card #1).

### Set aside for Sean (unattended night, 2026-12-25)
*What Claude did not do because it needs Sean.*
- The download of the two libraries (Q010).
- The merge of branch `claude/2026-12-25-template-and-demos`.

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- **B001 The PRBS input of the v3 script has one hold far outside its limits** (found by Claude, 2026-12-24). Symptom: the script asks for random holds of 5 to 20 s (250 to 1000 samples), but at its own settings one hold is 2506 samples (50 s). Cause: the whole difference to the wanted length (1506 samples) is put on one hold (the lines with `delta`). With another random seed the hold could become negative. Repro: `rng('default')`, then those lines with 2^18 steps. A fix changes the input, so new figures would differ from the saved ones: Sean decides (Q007). The same lines are in `script_AVAR_analyzePI.m`, where the result is within its limits. Status: open.

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- none

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W009**, change list, repo without template to template v1.10 (written 2026-12-25 00:40, before the changes):
  1. New `script_demo_AnalysisOfPID.m`: own header and demo list, bootstrap v1.8 verbatim (MUST 6).
  2. New `Installer/fcn_DebugTools_autoInstallRepos.m`: verbatim copy. `dependencies.json` stays `[]` for now, so nothing is installed (Q010).
  3. New `Functions/fcn_AnalysisOfPID_demoPanels.m`, `_demoMenu.m`, `_demoIcon.m` and their test scripts, copied and renamed.
  4. New `DemoScripts/` and `Documents/Documentation_AnalysisOfPID_DemoExplanation_<topic>.md` (W010).
  5. New `Images/README_IMAGES.md`; `Data/README_DATA.md` filled in; `.gitignore` gets `Data/answersSoFar_*.mat`.
  6. README: install steps, folders, demos, dependencies; its layout stays.
  7. Not changed, and why: the four main scripts and two short scripts keep their names, `gcf`/`gca` calls and positional style (a record of finished work; the names are cited by the figures' records). No file is deleted.

## Finished (newest first)
- 2026-12-25 W010 Four draft demos with explanation files and pictures, and the new function `fcn_AnalysisOfPID_simulateLoop` (the control loop in plain MATLAB, equal to the Simulink models). Sean's look at them is T001.
- 2026-12-25 W009 The repo follows IVSG template v1.10 (change list in Item notes).
- 2026-12-25 W006 What made each saved figure: the saved-figures file. The curves in the 39 `.fig` files were recomputed and matched, most to about 1 part in 10^13; in the five mean squared error figures only values of the PI curve were checked.
- 2026-12-25 Q004 A: `Untitled.m` is now `script_AVAR_plotErrorAndOutput.m`, `Untitlednew.m` is `script_AVAR_analyzeNoiseIntegral.m`, `StepIn_RW0p02_WN0p0004,mat.mat` lost its extra `,mat`, and the 8 figures in the repo root are in `Images/`. Merged as pull request 2, d1b4a79.
- 2026-12-25 W008 Small slips: header name, comment, Clegg legend and an erased figure (now 100004) in the v3 script; legend of figure 1 and two leftover lines in `script_AVAR_analyzePI.m`; the plant output was labeled "Integral of True Error" in `script_AVAR_plotErrorAndOutput.m`.
- 2026-12-25 B002 The compare script stopped when `flag_noise` was 0 or 1. Cause: its noise curve always used the random walk. Fix: it uses the simulated noise. Guard: case 20008 of `script_test_AnalysisOfPID_mainScripts.m`.
- 2026-12-25 W001 New README, merged by Sean (pull request 1, ed8a1d3).
- 2026-12-25 W005 Tests: two test scripts and a runner, `Functions/script_testAll_AnalysisOfPID.m`; all pass in R2025b, 47 s (commit: see git log).
- 2026-12-25 W003 `script_AVAR_resetPI.m` repaired; it runs in full (49 s). It stopped earlier than first reported: at its first simulation, because `time_period` was not defined. Also confirmed by runs and fixed: a window that was never simulated was plotted, the random walk and PRBS inputs were replaced by zeros, and it stopped without noise or with white noise only. Where the old script worked, the numbers are identical.
- 2026-12-25 W002 `script_AVAR_analyzePI.m` repaired with A = 1, tau = 3, td = 0.65 (D003); its PRBS input, which also stopped, works too.
- 2026-12-24 W007 `clear persistent` is harmless: the same simulation gives identical output before and after others, with and without that line, in both models. Guard: case 20003 of `script_test_AnalysisOfPID_models.m`.
- 2026-12-24 Project set up from Claude_BrennanStarterKit (core, matlab); CLAUDE.md filled in from the repo (skill bc-setup, BC007).
