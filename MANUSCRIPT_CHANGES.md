# Archived manuscript changes for modes 2–11

**For the current manuscript, use the [modes 1–10 checklist](MANUSCRIPT_CHANGES_MODE1.md).** The notes below apply only to the [archived workflow](https://github.com/JeffreyEarly/JPO2026_EddyTide/tree/fix/manuscript-figure-alignment).

Line numbers refer to the December 14, 2026 draft of `Final_version/Manuscript_revision_tracked.tex`. These proposed edits describe the archived runs and preserve the reported phase dates and both tables.

## Model setup and figures

- [ ] **Line 162.** Replace “four wavelengths of the lowest-mode wave beam” with “four wavelengths of the mode-one internal tide.” Mode 1 sets the domain width. The forced modes start at mode 2.
- [ ] **Line 162.** Replace “30 vertical modes” with “30 vertical grid points, retaining 19 modes ($j = 0,\ldots,18$).”
- [ ] **Lines 174 and 179.** Set $H_e = 300\sqrt{2}\,\mathrm{m} \approx 424\,\mathrm{m}$ and label the dotted horizontal line in the [Figure 1](https://github.com/JeffreyEarly/JPO2026_EddyTide/blob/556b531f57446ac3c3d7c6153744ad037e03eb8f/figure-scripts/Figure1_EddySchematic.m) caption $z = -H_e \approx -424\,\mathrm{m}$. Keep the streamfunction equation on line 168 unchanged.
- [ ] **Line 200.** Replace “the first ten baroclinic modes” with “ten baroclinic modes, $j = 2,\ldots,11$.”
- [ ] **Line 225.** In the [Figure 2](https://github.com/JeffreyEarly/JPO2026_EddyTide/blob/556b531f57446ac3c3d7c6153744ad037e03eb8f/figure-scripts/Figure2_TidalForcingScatter_IntFreq.m) caption, identify the dots in (a) as modes 2–11. In (b), the shading shows mode 11. The solid, dashed and dash-dotted black contours mark $\tilde{\omega}/f = 1.1$ for modes 11, 10 and 9, respectively. The white contours mark a geostrophic speed of 2 cm/s.
- [ ] **Line 324.** In the Figure 5 discussion, replace the clause beginning “which has a maximum” with “which peaks near a depth of $H_e/\sqrt{2} = 300\,\mathrm{m}$.” The archived profile peaks at the nearest grid point, 276 m deep.
- [ ] **Figure files.** Replace Figures 1, 2 and 7 with the outputs from the archived branch. [Figure 7c](https://github.com/JeffreyEarly/JPO2026_EddyTide/blob/556b531f57446ac3c3d7c6153744ad037e03eb8f/figure-scripts/Figure7_EnergyFluxTimeSeries.m) now shows the potential energy contribution to adaptive damping. Its caption can stay as written.

## Phase definition and supplemental experiment

- [ ] **Lines 303, 309 and 552.** Use the [phase criterion](https://github.com/JeffreyEarly/JPO2026_EddyTide/blob/556b531f57446ac3c3d7c6153744ad037e03eb8f/figure-scripts/computePhaseBoundaries.m) applied to the constant-stratification runs in the text and the captions of Figures 4 and 9. “Phase II begins when the rate of loss of geostrophic potential energy, including the mean density anomaly contribution, first exceeds 10% of its maximum. Phase III begins when that rate first falls below the threshold after the peak.” This reproduces days 289 and 465 for the unforced run, days 285 and 469 for the forced run, and all 24 entries in Tables 1 and 2.
- [ ] **Lines 268 and 577.** Limit the nonhydrostatic description to the constant-stratification runs. The exponential-stratification run in Figure S3 used hydrostatic dynamics in a 4 km deep domain. The internal tide was present initially and evolved without continuous forcing.
- [ ] **Line 577, for discussion.** Consider reporting the roughly 390-day delay as an observed difference between runs. The dynamics and depth also changed, and Figure S3 uses the kinetic energy growth criterion. Attributing the delay solely to stratification needs further justification.
