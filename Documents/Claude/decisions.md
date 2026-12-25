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
