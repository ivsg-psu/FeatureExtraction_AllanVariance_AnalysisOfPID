# Which script and settings made each saved figure

*Answers W006. Made by recomputing the curves, not from the file names.*

**Status:** BUILT, 2026-12-25, Sean Brennan (drafted with Claude, unattended; not yet seen by Sean).

## Review now

1. Section 3: four things a reader of these figures should know. The first two change what a figure seems to say.
2. Section 5: the best window depends on the noise that was drawn; section 5.1 has the averages of 100 draws.
3. Question Q008 at the end.

## 1. What it is for

The figures in `Images/` were exported by hand, and no script records which settings made which file. This file does. It lets a reader check a figure, or make it again.

**How it was found.** Each `.fig` file holds the numbers of its curves. The control loop was run again in plain MATLAB (`fcn_AnalysisOfPID_simulateLoop`) for a list of plants, inputs and noises, starting from `rng('default')` as the scripts do, and each stored curve was compared with the results. A curve counts as found when it agrees to about 1 part in 10^13; the zero-input figures agree to about 1 part in 10^7 with the noise as the scripts make it today, and exactly in the last digits stored when the noise is left as it was in an older version (section 3, item 4). In the five `MSE` and `MSEatTime` figures, only the value of the PI curve at three times was checked (100 iterations give it to all digits); their P and window curves were not. The `.eps` files hold no numbers that can be compared; they are taken to belong to the `.fig` of the same name.

## 2. The figures

All have 2^18 samples at 50 samples a second and white noise of power spectral density 0.0004, unless the row says otherwise. **Plant 1** is A = 1, tau = 3 s, td = 0.65 s; **plant 2** is A = 1, tau = 2 s, td = 0.32 s. Names starting with `pi_` are plant 1, and `pi2_` and `pi_2` plant 2. "PRBS" is the random on/off input between 1 and 2.

| Figures (`Images/`) | Plant | Input (`flag_input`) | Random walk in the noise | Script today |
|---|---|---|---|---|
| `pi_RW0p02inWN0p0004_` `AreaOfAVAR`, `AreaOfAVAR2`, `Response` | 1 | random walk, 0.02 (1) | none | `script_comparePandWindowedPIcontrollers` * |
| `pi_RW0p02inWN0p0004_` `MSE`, `MSEatTime` | 1 | random walk, 0.02 (1) | none | the same *, 100 iterations |
| `pi_RW0p2inWN0p0004_` `AreaOfAVAR`, `Response` | 1 | random walk, 0.2 (1) | none | the same * |
| `pi_2RW0p02inWN0p0004_` `AreaOfAVAR`, `Response` | 2 | random walk, 0.02 (1) | none | the same * |
| `pi_2RW0p2inWN0p0004_` `AreaOfAVAR`, `Response` | 2 | random walk, 0.2 (1) | none | the same * |
| `pi_ZinRW0p002WN0p0004_` `AreaOfAVAR`, `MSEatTime` | 1 | zero (0) | 0.002 | the same *, 100 iterations |
| `pi_ZinRW0p02WN0p0004_` `AreaOfAVAR`, `MSE`, `MSEatTime` | 1 | zero (0) | 0.02 | the same *, 100 iterations |
| `pi_PRBSinWN0p0004_` `AreaOfAVAR2`, `Response` | 1 | PRBS (4) | none | `script_comparePandWindowedPIcontrollers_v3` ** |
| `pi_PRBSinRW0p002WN0p0004_` (7 figures) | 1 | PRBS (4) | 0.002 | the same ** |
| `pi_PRBSinRW0p01WN0p0004_` `AreaOfAVAR`, `Response` | 1 | PRBS (4) | 0.01 | the same ** |
| `pi_PRBSinRW0p02WN0p0004_` `AreaOfAVAR`, `AreaOfAVAR2`, `Response` | 1 | PRBS (4) | 0.02 | the same ** |
| `pi2_PRBSinRW0p002WN0p0004_` (7 figures) | 2 | PRBS (4) | 0.002 | the same ** |
| `pi_ErrorIntegral` | 1 | PRBS (4), 4096 samples | no noise at all | the same, with `flag_noise = 0` |
| `pi_ErrorIntegral_ACC` | 1 | PRBS (4) | no noise at all | the same, with `flag_noise = 0` |
| `pi_SystemRep` | | a drawing, not made by a script | | |

\* In an older version: the P controller had a gain about 11% larger (section 3, item 2).
\** The `Response`, `Tracking` and `True` figures: as the script is today. The `AreaOfAVAR` figures: an older version (section 3, item 3).

## 3. What a reader should know

1. **Three `Response` figures show one curve too many, and the legend names the wrong one.** They were drawn twice into the same window without clearing it, so the curve of an earlier try is still there, in the same color and style. The legend belongs to the first curves drawn:

   | Figure | The legend says | The curve it belongs to | Also drawn, without a name |
   |---|---|---|---|
   | `pi2_PRBSinRW0p002WN0p0004_Response` | window 256 | window **512** | window 256 |
   | `pi_PRBSinRW0p01WN0p0004_Response` | window 32 | window **64** | window 32 |
   | `pi_PRBSinRW0p02WN0p0004_Response` | window 64 | window **32** | window 64 |

   The first one has a later version without this fault, `pi2_PRBSinRW0p002WN0p0004_Response_Clegg`. The other two have none.

2. **In the figures marked \*, P and PI control differ in their gain too.** The P controller there used Kp = tau/(A\*td); all others use 0.9\*tau/(A\*td). The older value is still in the scripts as a comment (`%tau/(A*td);`). So the difference between the P curve and the others is not from the integral alone. Today's scripts use 0.9 for all.

3. **The PRBS `AreaOfAVAR` figures use the size of the error's integral, without its sign.** They hold the Allan variance of `abs(integral of the true error)`, with the integral one sample late. The script and model today use the integral itself. For P control and short windows this changes nothing where the integral stays positive. Where it changes sign, the values differ:

   | Setting | Window | Area in the figure | Area with the script today |
   |---|---|---|---|
   | plant 1, RW 0.002 | 1024 | 161 | 203 |
   | plant 1, RW 0.01 | 32 | 1690 | 2740 |
   | plant 1, RW 0.02 | none (P) | 10200 | 13100 |
   | plant 2, RW 0.002 | 256 | 115 | 151 |

   The window with the smallest area is the same either way, in all four settings with a random walk.

4. In the zero-input figures the random walk did not start exactly at zero, as it does today. This changes the results by less than 0.2%.

## 4. The three `.mat` files in `Functions/`

No script loads them. Their names seem to list the settings: plant 1 (`P1`), `flag_input` 4 (`In4`), `flag_noise` 2 (`N2`).

| File | What it holds | Settings |
|---|---|---|
| `P1In4N21.mat` | mean squared errors, and Allan variances of the error's integral, for P, Clegg PI, 16 windows and PI; the lists of windows and intervals | plant 1, PRBS, random walk 0.002. The Allan variances agree with the v3 script today, to 1 part in 10^6. The mean squared errors do not equal one run (6% apart for P), so they are probably averages of several |
| `P1In4N22.mat` | the same | the same, with random walk 0.02 |
| `StepIn_RW0p02_WN0p0004.mat` | mean squared true and tracking errors for 20 controllers | not checked; by its name, a step input and random walk 0.02 |

## 5. The best window depends on the noise that was drawn

Three of the PRBS settings have figures that mark the window with the smallest area under the Allan variance curve. (In the figures for random walk 0.02, and for white noise only, the marked window of 64 is not the smallest.) Each area comes from **one** draw of the random noise. The search was repeated with 20 other draws; input, plant and noise levels stayed the same (the script's own calculation, as it is today):

| Setting | Marked in the figure | Best in 20 other draws, by area | Best in the same draws, by mean squared error |
|---|---|---|---|
| plant 1, random walk 0.002 | window 512 | PI 10 times, window 512 twice, other windows 8 times (32 to 4096) | PI 19 times, window 8 once |
| plant 1, random walk 0.01 | window 32 | PI 10 times, P 5 times, windows 5 times (2 to 512), window 32 never | PI 12 times, P 6 times, windows 8 and 16 once each |
| plant 2, random walk 0.002 | window 256 | PI 10 times, window 256 twice, other windows 8 times (1 to 2048) | PI 17 times, windows 1 and 8 three times |

So these figures show that some window can do better than both P and PI control for a given noise. They do not show that the marked window is the best one for that noise *level*. The area varies so much between draws, probably because a random walk drifts differently each time and the integral of the error adds the drift up.

### 5.1 Averages of 100 draws

`script_AnalysisOfPID_averageNoiseDraws` (Q009 A) repeats the comparison for 100 draws and averages the areas. All controllers get the same noise in a draw, so they are compared by their difference in each draw. "+/-" is one standard error of that difference; a difference below about 2 of them cannot be told from chance.

| Setting | Marked in the study | Smallest average area | That window, compared with PI | The marked window, compared with PI | Best most often |
|---|---|---|---|---|---|
| plant 1, random walk 0.002 | 512 | window 2048 | 3% smaller, not told apart (-57 +/- 62, of 2081) | 13% larger, not told apart (278 +/- 200) | PI, 48 of 100 draws |
| plant 1, random walk 0.01 | 32 | window 64 | 17% smaller (-9000 +/- 3600, of 52000) | 17% smaller (-8800 +/- 4200) | PI, 48 of 100; P, 29 of 100 |
| plant 2, random walk 0.002 | 256 | window 1024 | 3% smaller, not told apart (-54 +/- 45, of 2081) | 4% larger, not told apart (74 +/- 150) | PI, 48 of 100 draws |

What this says:

1. **With the small random walk (0.002), no window is shown to beat PI control.** In the study's draw, the marked window had about a quarter of PI's area; on average that advantage is gone. For plant 1, the marked window 512 is also worse than the best window, 2048.
2. **With the larger random walk (0.01), a window does help on average, but no single length stands out.** All windows from 1 to 512, and P control, cannot be told apart from the best one, 64. The marked window 32 is among them.
3. **By mean squared error**, PI control has the smallest average in both settings with random walk 0.002. With 0.01, window 8 has it, and P control and the windows from 1 to 32 cannot be told apart from it.

![Average area against the window length, plant 1, random walk 0.002](../Images/SavedFigures_averageNoiseDraws_tau3_RW0p002.png)

![Average area against the window length, plant 1, random walk 0.01](../Images/SavedFigures_averageNoiseDraws_tau3_RW0p01.png)

![Average area against the window length, plant 2, random walk 0.002](../Images/SavedFigures_averageNoiseDraws_tau2_RW0p002.png)

The bars in the pictures are for each average by itself. They are wider than the differences between controllers in the table, since a draw with a large drift raises all areas together.

**Checked:** given the study's own noise, the script gives the same areas and errors as the v3 script with its Simulink model, at 2^12 samples (test case 20010); its first 20 draws equal those of the table above; and each half of the 100 draws gives the same best window as all of them.

**Limits:** all draws use the study's one PRBS input, with its 50 s hold (bug B001 in the work queue), one level of white noise and the study's one set of gains. The two-standard-error rule is applied to each controller by itself, not corrected for comparing 18 of them.

## Tests for the user

(none: everything here was checked by calculation)

## Open questions

### Question list

- **Q008.** What should be done about the three figures whose legend names the wrong curve, and the figures with the older gain or measure (section 3)? (A) *Recommended.* Leave the saved figures as the record of what was done, with this file as the explanation; make corrected ones beside them, with new names, only for figures that go into a new paper or talk. (B) Make corrected versions of all of them now, beside the old ones. (C) Leave everything, and make nothing new.

## Change log

- 2026-12-25, Claude: section 5.1 and its script added. **Q009** (closed), should the study's comparison be repeated with many draws of the noise, so that the best window is that of an average? (A) Yes, in a new script that leaves the study's scripts alone. (B) No, this file's note is enough. Sean: "A: Yes, new script" (2:43 AM).
- 2026-12-25, Claude (unattended, W006): first version.

## Sources

- The `.fig` and `.mat` files named above.
- Claude's scripts, on this PC in `Project_AnalysisOfPID\scratch`: `claudeRun_matchFigures.m`, `claudeRun_matchRest.m`, `claudeRun_matchAbs.m`, `claudeRun_seeds.m`.
