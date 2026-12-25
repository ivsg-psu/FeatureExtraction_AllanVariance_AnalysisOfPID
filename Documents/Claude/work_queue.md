# Work queue: AnalysisOfPID   (updated 2026-12-25)
Next IDs: Q007 · S001 · W009 · D004 · T001 · B003 · L001 · R001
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
- **BreakDataIntoLaps**: the IVSG repo this one was copied from in 2023.

## Priorities
*As of: 2026-12-25 00:03*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md. The order below is Claude's proposal.*

### #1 The new README is reviewed and merged
*The old README described BreakDataIntoLaps. Claude wrote a new one from the code and checked its commands by running them.*
- **Status:** Now
- **Goal:** G2
- **What:** Review `README.md`, then merge the branch `claude/2026-12-24-kit-add`, which also holds the kit files, the two script repairs and the tests.
- **Why:** On GitHub, the repo still says it does something else.
- **How:** Read it on the pull request; Claude changes what Sean marks.
- **Then:** Claude starts a new branch for the next work.
- **Next by:** Sean
- **Next:** Review the pull request and merge it.
- **Sean's part:** Light: a review and a merge, 15 min
- **Duration:** Claude 10 min, Sean 15 min
- **Can start:** now
- **As of:** 2026-12-25 00:03
- **ID:** W001

### #2 Each saved figure can be traced to its script and settings
*The figures were exported by hand. File names carry some settings, but not the script, model version or plant values.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Record which script makes which figure in `Images/` and the repo root, and sort the leftovers: three `.mat` files no script loads, model versions `_v2` and `_v3` no script uses, `Untitled.m`, `Untitlednew.m`, and 8 figures in the root.
- **Why:** Without it, no published figure can be checked or made again.
- **How:** Claude proposes a table from names and code; Satya Prasad or Sean fills the gaps.
- **Then:** Files are renamed or moved only as Sean answers Q004.
- **Next by:** Sean
- **Next:** Answer Q004.
- **Sean's part:** Light: one answer, then gaps in the table
- **Duration:** Claude 40 min, Sean 15 min
- **Can start:** after Q004
- **Waits on:** Q004
- **As of:** 2026-12-25 00:03
- **ID:** W006

### #3 The four shared functions here match AllanVarianceClassLibrary
*Sean decided that the library is their home and copies follow it. Two slips in the fast AVAR function are reported there; neither affects the results of the scripts.*
- **Status:** Blocked
- **Goal:** G1
- **What:** Replace the four `fcn_AVAR_` copies with the library's released versions. Reported: a wrong-input message that ends in "Assertion failed", and a stop when the debug flag is on (confirmed here by a run).
- **Why:** Copies that drift apart give different answers in different repos.
- **How:** Fixes are made in the library; request REQ_AnalysisOfPID_W004 sent 2026-12-24.
- **Then:** Claude copies the released versions here and runs the tests.
- **Next by:** AllanVarianceClassLibrary
- **Next:** Fix the functions and make a release.
- **Sean's part:** Light: merge and release in the library
- **Duration:** Claude 20 min, Sean 5 min
- **Can start:** after the library's release
- **Waits on:** AllanVarianceClassLibrary (REQ_AnalysisOfPID_W004)
- **As of:** 2026-12-25 00:03
- **ID:** W004

### #4 Small slips in labels and headers are corrected
*Small things that mislead a reader but change no computed value. The list is in Item notes. The headers of the two repaired scripts are already done.*
- **Status:** Now
- **Goal:** G1
- **What:** Correct header names, labels and one overwritten figure, together with the two open bugs below.
- **Why:** A wrong label on a plot can end up in a paper.
- **How:** One small batch on a new branch, after the merge; tests afterwards.
- **Then:** Sean reviews the batch.
- **Next by:** Claude
- **Next:** Make the edits on a new branch after the merge.
- **Sean's part:** Light: a review
- **Duration:** Claude 15 min, Sean 5 min
- **Can start:** after the merge
- **As of:** 2026-12-25 00:03
- **ID:** W008

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q004** May Claude tidy the leftovers in AnalysisOfPID: give `Untitled.m` and `Untitlednew.m` real names, move the 8 figures in the repo root to `Images/`, and correct the name `StepIn_RW0p02_WN0p0004,mat.mat`? (A) Yes, by `git mv` in a commit Sean reviews; the three unused `.mat` files and the two unused models stay. (B) Yes, and also remove from git the files no script uses (three `.mat` files, 225 MB, and models `_v2` and `_v3`); they stay in the history, so the repo does not shrink. (C) No, leave everything where it is.
- **Q005** Who uses AnalysisOfPID now? (A) Nobody in particular: it is kept as the record of Satya Prasad's study. (B) IVSG students or staff: Sean names them. (C) People outside IVSG too.
- **Q006** Which window lengths should `script_AVAR_resetPI.m` compare? As committed by its author it runs PI only, so its figures show one curve. (A) P, 1024, 4096 samples and PI, which shows all three kinds; about 5 min instead of 1 (a guess from the number of steps). (B) PI only, as now. (C) Other lengths, which Sean gives.

### Tests to run
*T-step ranges and the design file they are in.*
- none

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- **B001 The PRBS input of the v3 script has one hold far outside its limits** (found by Claude, 2026-12-24). Symptom: the script asks for random holds of 5 to 20 s (250 to 1000 samples), but at its own settings one hold is 2506 samples (50 s). Cause: the whole difference to the wanted length (1506 samples) is put on one hold, lines 94-101. With another random seed the hold could become negative. Repro: `rng('default')`, then those lines with 2^18 steps. A fix changes the input, so new figures would differ from the saved ones: Sean decides. The same lines are in `script_AVAR_analyzePI.m`, where the result is within its limits. Status: open.
- **B002 The compare script stops when `flag_noise` is 0 or 1** (found by Claude, 2026-12-25). Symptom: "Unrecognized function or variable 'random_walk'" at line 178 (run with 0; 1 is from reading). Expected: the plot without that noise. Its own setting, 2, works. Status: open, with W008.

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- none

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W008**, from reading:
  1. The compare script's and the v3 script's headers: the v3 script has the compare script's name.
  2. v3 script, line 45: the comment says 1e30 marks PI, the code uses `intmax()`.
  3. v3 script, lines 218 and 281: both draw into figure 100001, so the first plot is erased.
  4. `Untitled.m:23-26`: plots `plant_output` under the label "Integral of True Error".
  5. v3 script, lines 307-319: the "Clegg" case (-1) gets the legend text "m_i = -1".
  6. `script_AVAR_analyzePI.m`, figure 1: the legend "True, Tracking" is put on curves that are window lengths. In its PRBS part, a leftover line prints a sum and another plots the input into whatever figure is current.

## Finished (newest first)
- 2026-12-25 W005 Tests: two test scripts and a runner, `Functions/script_testAll_AnalysisOfPID.m`; all pass in R2025b, 47 s (commit: see git log).
- 2026-12-25 W003 `script_AVAR_resetPI.m` repaired; it runs in full (49 s). It stopped earlier than first reported: at its first simulation, because `time_period` was not defined. Also confirmed by runs and fixed: a window that was never simulated was plotted, the random walk and PRBS inputs were replaced by zeros, and it stopped without noise or with white noise only. Where the old script worked, the numbers are identical.
- 2026-12-25 W002 `script_AVAR_analyzePI.m` repaired with A = 1, tau = 3, td = 0.65 (D003); its PRBS input, which also stopped, works too.
- 2026-12-24 W007 `clear persistent` is harmless: the same simulation gives identical output before and after others, with and without that line, in both models. Guard: case 20003 of `script_test_AnalysisOfPID_models.m`.
- 2026-12-24 Project set up from Claude_BrennanStarterKit (core, matlab); CLAUDE.md filled in from the repo (skill bc-setup, BC007).
