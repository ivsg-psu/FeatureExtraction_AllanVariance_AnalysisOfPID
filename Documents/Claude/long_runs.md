# Long runs

One row per run over 5 minutes, or a full-size run of a main script. Read this before starting a run, and do not repeat one whose code, settings and inputs have not changed since its row.

| Script | Commit | Settings and random seed | Start and end (ET) | Results | What it showed |
|---|---|---|---|---|---|
| `script_AVAR_resetPI` | 00bbc83 | as committed, 100 iterations, `rng('default')` | 2026-12-24, about 11:50 PM, 49 s | not saved | Runs to its end |
| `script_comparePandWindowedPIcontrollers` | ed8a1d3 (script unchanged since 2786bf3) | as committed, 2^18 steps, `rng('default')` | 2026-12-24, about 11:50 PM, 213 s | not saved | Runs to its end |
| `script_comparePandWindowedPIcontrollers_v3` | ed8a1d3 (script unchanged since 2786bf3) | as committed, 2^18 steps, `rng('default')` | 2026-12-24, about 11:50 PM, 115 s | not saved | Runs to its end |
| Claude's `claudeRun_matchFigures` (scratch) | working copy after d1b4a79 | 34 settings, 2^18 steps, plain MATLAB loop, `rng('default')` for each | 2026-12-25, 00:41 to 00:46 | `Project_AnalysisOfPID\scratch\figureMatches.txt`; summary in `Documents/Documentation_AnalysisOfPID_SavedFigures.md` | Which settings made each saved figure |
| Claude's `claudeRun_seeds` (scratch) | the same | 3 settings, the study's noise and 20 other draws (`rng(1)` to `rng(20)` for the noise), 18 controllers, 2^18 steps | 2026-12-25, about 00:51, 91 s | `Project_AnalysisOfPID\scratch\seeds.mat`; summary in the same document, section 5 | The best window changes with the noise drawn |
| `script_AnalysisOfPID_averageNoiseDraws` | working copy after 74f6dd0 (only its plot code changed afterwards) | as committed: 3 settings, 100 draws (`rng(1)` to `rng(100)` for the noise), 19 controllers, 2^18 steps | 2026-12-25, about 02:44 to 02:51, 366 s | `Project_AnalysisOfPID\scratch\averageDraws.mat`; summary in the same document, section 5.1 | With random walk 0.002 no window is shown to beat PI on average; with 0.01 windows do, but no single length stands out |
