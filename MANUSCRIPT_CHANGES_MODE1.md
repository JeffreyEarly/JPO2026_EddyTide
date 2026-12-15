# Manuscript changes for modes 1–10 with WVM 4.4.1

Use this checklist for the two 600-day C++ runs on `experiment/wvm4-mode-one`. [MANUSCRIPT_CHANGES.md](MANUSCRIPT_CHANGES.md) covers the archived modes 2–11 runs. Line numbers below refer to `Final_version/Manuscript_revision_tracked.tex` at `c1b9ea9` (15 December 2026).

**The main conclusion holds.** Geostrophic self-interactions dominate the conversion of potential to kinetic energy. The two runs have similar instability timing. The corrected forced run ends with 35.9% less wave energy than the archived forced run. The beam weights, model version and integrator changed together, so the comparison cannot isolate the effect of adding mode 1.

## Model and figures

- [ ] **Lines 162, 268 and 603.** Specify 256 × 256 × 30 grid points with 19 retained vertical modes ($j = 0, \ldots, 18$), including 18 baroclinic modes. Replace “dozens of baroclinic modes.” Both constant-stratification simulations are nonhydrostatic and use the native C++ integrator with six-hour output.
- [ ] **Lines 168–179 and 324.** Keep the current streamfunction and its 424 m e-folding depth. Correct the Figure 1 label to $z = -H_e \approx -424\,\mathrm{m}$. The [initializer](simulation-scripts/EddyTideSimulationMinimal.m) uses a 300 m Gaussian width. The initial potential energy peaks near $H_e/\sqrt{2} = 300\,\mathrm{m}$, sampled at 276 m. Replace “half of the vertical decay scale.”
- [ ] **Lines 200–205, 225 and 283.** Keep “first ten baroclinic modes” and the reported surface speeds. Four mode-1 wavelengths span the domain. Both cases start with the same beam. Only the forced run maintains the ten amplitudes. In Figure 2b, mode 10 is shaded. The solid and dashed 1.1 contours are modes 10 and 9. Remove the mode-8 contour description because its minimum is 1.1025. White contours mark 2 cm/s.
- [ ] **Lines 272 and 285–289, [Figure 3](figure-scripts/Figure3_EddySnapshots.m).** List days 0, 200, 300, 400 and 600 in the caption. The second column shows the cyclonic ring on day 200. The fourth shows the elongated tripolar structure on day 400. Check any separate claims about when features first appear or intensify against the videos.
- [ ] **Figure files.** Replace Figures 2–9 with the [MakeAllFigures](figure-scripts/MakeAllFigures.m) outputs in `figures-unforced/`. Figure 7c already plots potential energy damping. Line 178 loads `Figure1_EddySchematic_updated.png`, which already marks the 424 m depth. If using the regenerated schematic, change that filename to `Figure1_EddySchematic.png`.

## Phase definition and dates

- [ ] **Lines 303, 309 and 552, Figures 4 and 9.** Use the same [phase definition](figure-scripts/computePhaseBoundaries.m) in the text and captions.

> We estimated the growth rate of geostrophic kinetic energy from its change over 24 hours, advancing the interval in six-hour steps and assigning each rate to the midpoint. Phase II begins when the rate first exceeds 10% of its peak value. Phase III begins when the rate first falls below that threshold after the peak.

| Simulation | Phase II begins (day) | Peak growth (day) | Phase III begins (day) |
|---|---:|---:|---:|
| Unforced | 285.75 | 406 | 466.50 |
| Continuously forced | 287.50 | 405.50 | 468.50 |

- [ ] **Line 309.** Replace the sentence linking the third and fourth columns of Figure 3 to the two phase boundaries. Day 300 is early in Phase II. Day 400 is near peak kinetic energy growth on day 406, well before Phase III.
- [ ] **Lines 343–351.** Figure 6 shows days 0, 286, 466 and 600. Describe the middle snapshots as near the phase transitions. The last saved records before the boundaries are days 285.50 and 466.25.
- [ ] **Lines 545–547.** Replace the claim of earlier, longer instability under continuous forcing. Phase II starts 1.75 days later in the forced run and lasts only 0.25 day longer. Both runs reach about 4.88 times their initial geostrophic kinetic energy.

## Energy, fluxes and tables

- [ ] **Lines 293–307 and 330.** In Figure 4, unforced total, geostrophic and wave energy decrease by 1.00%, 1.23% and 0.53%, respectively. Potential enstrophy falls 29.5%, fastest near day 479. Squared geostrophic shear peaks at 2.65 times its initial value near day 443. Figure 5a–c use the initial grid mean of total **geostrophic** energy.
- [ ] **Lines 95, 320, 503–513 and 575.** Describe net wave–eddy exchange as small relative to the conversion. Damping accounts for most of the small geostrophic loss. Both kinetic and potential damping contribute, and the sampled budget does not close exactly. Figure 7 includes the mean density anomaly in geostrophic potential energy and uses a 21-record moving mean for display. Figures 4 and 9 exclude that anomaly.
- [ ] **Lines 521–524 and 562–565.** Replace both table bodies using the two blocks in `Tables.tex` alongside the figures. [The table script](figure-scripts/Table1_EnergyFluxRMS.m) averages each spectral cell over its phase before computing the RMS across cells. Each boundary record belongs to the new phase.

| RMS flux (GM/yr) | Phase I | Phase II | Phase III |
|---|---:|---:|---:|
| Unforced · ggg cascade | 6.3e−5 | 1.8e−3 | 1.0e−3 |
| Unforced · ggw cascade | 4.6e−6 | 7.1e−5 | 1.4e−5 |
| Unforced · ggw transfer | 9.8e−7 | 3.9e−6 | 6.4e−6 |
| Unforced · wwg transfer | 4.3e−6 | 4.6e−6 | 1.1e−5 |
| Forced · ggg cascade | 6.6e−5 | 1.8e−3 | 9.8e−4 |
| Forced · ggw cascade | 4.6e−6 | 7.1e−5 | 1.6e−5 |
| Forced · ggw transfer | 1.4e−6 | 4.2e−6 | 9.7e−6 |
| Forced · wwg transfer | 4.7e−6 | 1.3e−5 | 2.4e−5 |

- [ ] **Lines 95, 513, 531, 547 and 575.** Replace broad orders-of-magnitude claims with Phase II ratios from unrounded fluxes. The ggg cascade is about 25 times the ggw cascade in both runs. It is 391 times the larger transfer term in the unforced run and 143 times that term in the forced run. The forced ggw cascade is only 5.6 times the larger transfer term.

## Checks before submission

- [ ] **Lines 285–289, 320, 535 and 573.** Regenerate Videos S1–S2 and their stills. Recheck satellite locations and the claim of a subsurface maximum at 689 m. Verify the separate no-tide control and the claimed dominance of one individual ggw interaction. The four aggregate fluxes alone cannot establish that ranking.
- [ ] **Lines 268 and 577, Figure S3.** Identify the historical exponential-stratification experiment as hydrostatic, 4 km deep and unforced after initialization. Check its onset with the same phase rule before quoting a delay. The experiments differ in more than stratification.
- [ ] **Lines 268, 603 and 628, and `references.bib`.** Update the model citation from 4.0.7 to the [WVM 4.4.1 snapshot](https://github.com/JeffreyEarly/OceanKit/tree/cad39bed5910c1a47faa9b089f13db66ad6a1ab1/WaveVortexModel-4.4.1) (September 2026). Record WaveVortexModelDiagnostics 1.0.6. Once archived, cite the study-code version and DOI that reproduce these runs and figures. Check coverage of the supplemental material before submission.
