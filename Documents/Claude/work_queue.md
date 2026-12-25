# Work queue: AnalysisOfPID   (updated 2026-12-24)
Next IDs: Q005 · S001 · W009 · D003 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) The controller comparison is correct and each saved figure can be made again from a script, for whoever publishes or builds on it.** Done when: every kept script runs to its end, and each figure names the script and settings that make it.
- **G2 (draft) A new reader can learn from the README what this repo does and run it.** Done when: the README describes this repo and its commands work after a fresh clone.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **AVAR, FAVAR**: Allan variance, and the fast way to compute it.
- **Windowed PI**: PI control whose integral covers only a limited window of past samples.
- **Clegg**: the fourth controller case in the v3 script, selected by window length -1.
- **v3 script**: `Functions/script_comparePandWindowedPIcontrollers_v3.m`, the longest of the four main scripts.
- **BreakDataIntoLaps**: the IVSG repo this one was copied from in 2023.

## Priorities
*As of: 2026-12-24 23:26*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md. The order below is Claude's proposal.*

### #1 script_AVAR_analyzePI runs to its end
*The plant values are commented out, and the script clears the workspace first, so it stops at its first use of them. Found by reading; not run.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Give `Functions/script_AVAR_analyzePI.m` its plant values `A`, `tau`, `td` again (lines 47-52 are comments, line 10 is `clearvars`, line 54 uses them).
- **Why:** As committed, the script cannot produce any result.
- **How:** Sean says which of the two commented value sets is meant; Claude restores it. Test: run it hidden to the end.
- **Then:** Claude checks its plots; the legend "True, Tracking" is put on curves that are window lengths (lines 175-179).
- **Next by:** Sean
- **Next:** Answer Q003.
- **Sean's part:** Light: one answer
- **Duration:** Claude 15 min, Sean 2 min
- **Can start:** after Q003
- **Waits on:** Q003
- **As of:** 2026-12-24 23:26
- **ID:** W002

### #2 script_AVAR_resetPI runs to its end and uses the input it is told to use
*The last figure asks for a window of 4 samples that was never simulated, so the script stops there after its 100 simulations. Its input setting is also ignored for two choices. Found by reading; not run.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Repair `Functions/script_AVAR_resetPI.m`: line 41 simulates only plain PI (1e30), line 422 plots windows 4 and 1e30, so line 455 asks for color number 0. Lines 136-142 replace the random walk and PRBS inputs with zeros. With one window, line 445 labels the PI curve "P".
- **Why:** The script stops before its main figure, and inputs 1 and 4 would silently give a zero input.
- **How:** Test: set `number_of_iterations = 1` in a scratch copy and run it hidden; an error at line 455 confirms the first point. The same run shows whether the model needs `time_period`, which only this script leaves undefined.
- **Then:** Claude proposes the fix for Sean to review.
- **Next by:** Sean
- **Next:** Answer Q003.
- **Sean's part:** Light: one answer
- **Duration:** Claude 30 min, Sean 2 min
- **Can start:** after Q003
- **Waits on:** Q003
- **As of:** 2026-12-24 23:26
- **ID:** W003

### #3 It is known whether "clear persistent" does what the scripts expect
*A suspected slip: `clear persistent` is not a listed MATLAB option, so it probably only clears a variable of that name. Nothing shows yet that results are affected.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Find out whether controller state carries over from one simulation to the next. The line is in all four main scripts (analyzePI:135, resetPI:151, compare:113, v3:152).
- **Why:** If state carried over, every window length after the first would start from the wrong integral.
- **How:** Test: simulate the same case twice in a row in one session, with another window length between, and compare the outputs. Equal outputs settle it as harmless.
- **Then:** Equal: Claude notes it and closes the card. Different: it becomes a bug item.
- **Next by:** Claude
- **Next:** Run the two-run comparison once Sean has confirmed the goals.
- **Sean's part:** Unattended: nothing
- **Duration:** Claude 20 min
- **Can start:** after Q001
- **Waits on:** Q001 (goals)
- **As of:** 2026-12-24 23:26
- **ID:** W007

### #4 The README describes this repo
*The whole README is the one of BreakDataIntoLaps, whose code was removed here in 2024. It tells the reader to clone that repo and run a demo that is not here.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Replace `README.md`; no function, script or picture it names is in this repo. `Data/README_DATA.md` is an unfilled template.
- **Why:** A visitor is told the repo does something else, and its instructions lead to another repo.
- **How:** Claude drafts from the scripts and function headers in the usual IVSG layout; Sean reviews.
- **Then:** Sean merges it with the next batch of work.
- **Next by:** Sean
- **Next:** Answer Q002.
- **Sean's part:** Light: one answer, then a review of the draft
- **Duration:** Claude 30 min, Sean 15 min
- **Can start:** after Q002
- **Waits on:** Q002
- **As of:** 2026-12-24 23:26
- **ID:** W001

### #5 Each saved figure can be traced to its script and settings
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
- **As of:** 2026-12-24 23:26
- **ID:** W006

### #6 The four shared functions here match AllanVarianceClassLibrary
*Sean decided that the library is their home and copies follow it. Two slips were seen here in the fast AVAR function; neither affects the results of the scripts.*
- **Status:** Blocked
- **Goal:** G1
- **What:** Compare the four `fcn_AVAR_` files with the library's. Seen in `Functions/fcn_AVAR_favar.m`: line 65 expects "N >= 5" while the checker says "N >= 3" (`fcn_AVAR_checkInputsToFunctions.m:229`), so bad input ends in "Assertion failed"; with debug on, line 150 uses `fig_num`, which is never set (line 86 sets another name).
- **Why:** Copies that drift apart give different answers in different repos.
- **How:** Fixes are made in the library. The message mismatch is already its own item there (its W003); the debug slip would go as a change request.
- **Then:** Claude copies the library's released versions here.
- **Next by:** AllanVarianceClassLibrary
- **Next:** Fix the functions and make a release.
- **Sean's part:** Light: allow this repo to read the library folder, or make the comparison in the library's session
- **Duration:** Claude 20 min, Sean 2 min
- **Can start:** after the library's release
- **Waits on:** AllanVarianceClassLibrary
- **As of:** 2026-12-24 23:26
- **ID:** W004

### #7 Small slips in labels and headers are corrected
*Five small things that mislead a reader but change no computed value. The list is in Item notes.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Correct header names, labels and one overwritten figure.
- **Why:** A wrong label on a plot can end up in a paper.
- **How:** One small batch, after the scripts to keep are known.
- **Then:** Sean reviews the batch.
- **Next by:** Claude
- **Next:** Make the edits once Q003 is answered.
- **Sean's part:** Light: a review
- **Duration:** Claude 15 min, Sean 5 min
- **Can start:** after Q003
- **Waits on:** Q003
- **As of:** 2026-12-24 23:26
- **ID:** W008

### #8 The functions and one short simulation have tests
*There is no test script or runner here. The function headers name test scripts that are not in this repo.*
- **Status:** Waiting
- **Goal:** G1
- **What:** One short test per main script (few steps, one run) that checks it finishes and gives the expected numbers. Tests of the shared functions belong in the library.
- **Why:** Two of the four main scripts stop, and nothing noticed.
- **How:** After the scripts to keep are repaired.
- **Then:** Claude adds a runner and names it in CLAUDE.md.
- **Next by:** Claude
- **Next:** Plan the tests once the two scripts above run.
- **Sean's part:** Light: a review
- **Duration:** Claude 60 min, Sean 10 min
- **Can start:** after the repairs of analyzePI and resetPI
- **Waits on:** W002, W003
- **As of:** 2026-12-24 23:26
- **ID:** W005

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** Are the two draft goals for AnalysisOfPID right: (G1) the controller comparison is correct and each saved figure can be made again, (G2) a new reader can understand and run it from the README? (A) Yes, both. (B) Only G2: the repo is an archive of finished work, so the scripts are left as they are. (C) Other: Sean says what the repo is for. Please add who uses it now.
- **Q002** May Claude replace the README of AnalysisOfPID? All of it describes another repo, BreakDataIntoLaps. (A) Yes, a new README in the usual IVSG layout, written from the code, for Sean to review. (B) Only a short README for now: title, purpose, list of scripts. (C) No, leave it.
- **Q003** What should happen to the two AnalysisOfPID scripts that stop with an error, `script_AVAR_analyzePI.m` (plant values commented out) and `script_AVAR_resetPI.m` (last figure asks for a window that was not simulated)? (A) Repair both, using the plant values A = 1, tau = 3, td = 0.65 that the other two unversioned scripts use. (B) Repair both, but analyzePI with A = 1, tau = 2, td = 0.32, as in the v3 script. (C) Leave both as unfinished trials; the README says so.
- **Q004** May Claude tidy the leftovers in AnalysisOfPID: give `Untitled.m` and `Untitlednew.m` real names, move the 8 figures in the repo root to `Images/`, and correct the name `StepIn_RW0p02_WN0p0004,mat.mat`? (A) Yes, by `git mv` in a commit Sean reviews; the three unused `.mat` files and the two unused models stay. (B) Yes, and also remove from git the files no script uses (three `.mat` files, 225 MB, and models `_v2` and `_v3`); they stay in the history, so the repo does not shrink. (C) No, leave everything where it is.

### Tests to run
*T-step ranges and the design file they are in.*
- none

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- none (suspected ones are cards until a test shows them)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- none

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W008**, all from reading:
  1. All four main scripts have the header name `script_comparePandWindowedPIcontrollers.m`.
  2. `script_comparePandWindowedPIcontrollers_v3.m:45`: the comment says 1e30 marks PI, the code uses `intmax()`.
  3. Same file, lines 218 and 281: both draw into figure 100001, so the first plot is erased.
  4. `Untitled.m:23-26`: plots `plant_output` under the label "Integral of True Error".
  5. Same v3 file, lines 307-319: the "Clegg" case (-1) gets the legend text "m_i = -1".

## Finished (newest first)
- 2026-12-24 Project set up from Claude_BrennanStarterKit (core, matlab); CLAUDE.md filled in from the repo (skill bc-setup, BC007).
