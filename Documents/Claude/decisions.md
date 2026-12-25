# Decisions: AnalysisOfPID
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-24 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-24, time not recorded here · Sean Brennan, for all AllanVariance repos
Relayed by the Kit session's setup message (in its wording, not Sean's own words):
1. No private files; normal reading is allowed.  ← Kit Q316 A
2. AllanVarianceClassLibrary is the home of the shared `fcn_AVAR_` functions, and copies here follow it.  ← Kit Q322 A
3. Files over 20 MB already in git stay, as recorded exceptions.  ← Kit Q324 A
Why: not given in the message.
Affects: CLAUDE.md, style_exceptions.md, W004.

## D003 · 2026-12-24, before 11:41 PM ET · Sean Brennan
Clicked in the Kit's chat (Kit Q325, Q326) and relayed by the Kit session, in its wording:
1. Both goals accepted.  ← Q001 (who uses the repo stays open: Q005)
2. A new README in the usual IVSG layout, written from the code, for Sean to review.  ← Q002
3. Repair both scripts; `script_AVAR_analyzePI.m` uses A = 1, tau = 3, td = 0.65.  ← Q003
Why: not given in the message.
Affects: W001, W002, W003, README.md.

## D004 · 2026-12-25 00:08 ET · Sean Brennan
"A: Rename and move": the two untitled scripts get real names, the 8 figures in the repo root move to `Images/`, the `.mat` file's name is corrected; the unused `.mat` files and models stay.  ← Q004
Why: not given.
Affects: W006, Functions/, Images/, style_exceptions.md.

## D005 · 2026-12-25 01:29 ET · Sean Brennan
"A: Yes, download": the IVSG installer may download AllanVarianceClassLibrary and DebugTools into `Utilities/`; the library's functions replace the copies.  ← Q010
Why: not given.
Affects: W004, dependencies.json, Archive/, README.md, CLAUDE.md.

## D006 · 2026-12-25 02:43 ET · Sean Brennan
"A: Yes, new script": a new script averages the study's comparison over many draws of the noise; the study's own scripts stay as they are.  ← Q009
Why: not given.
Affects: W011, Functions/script_AnalysisOfPID_averageNoiseDraws.m, the saved-figures file.
