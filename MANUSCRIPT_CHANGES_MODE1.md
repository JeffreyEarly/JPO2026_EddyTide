# Manuscript changes for modes 1–10 with WVM 4.4.1

This checklist covers the two 600-day constant-stratification runs and the 1,200-day exponential-stratification run on `experiment/wvm4-mode-one`. Line numbers refer to `Final_version/Manuscript_revision_tracked.tex` and `Final_version/Supplemental_material.tex` at Overleaf revision `758284a` (15 December 2026). [MANUSCRIPT_CHANGES.md](MANUSCRIPT_CHANGES.md) covers the archived modes 2–11 runs.

**The main conclusion holds for both constant-stratification runs.** Geostrophic self-interactions dominate the conversion of potential to kinetic energy. The two runs have similar instability timing. In the exponential run, Phase II starts **141.5 days later** than in the unforced constant-stratification run. Figure S3 shows a similar conversion, but it does not measure wave–eddy energy exchange.

**Already updated in Overleaf.** Figures 1–9 are in place. Figure 2b identifies the contours for modes 10 and 9 correctly. Figure 3 and its caption use days 0, 200, 300, 400 and 600. Figure 5 describes the correct normalization. For future exports, [Figure 3](figure-scripts/Figure3_EddySnapshots.m) writes `Figure3_EddySnapShots.png` and the draft loads `Figure3_EddySnapShots_day200_400.png`.

**For comparison with the archive.** The corrected forced run ends with 35.9% less wave energy than the archived forced run. The beam weights, model version and integrator changed together, so the comparison cannot isolate the effect of adding mode 1.

## Model and figures

- [ ] **Lines 162, 202, 268 and 603.** The constant-stratification runs use 256 × 256 × 30 grid points with 19 retained vertical modes ($j = 0, \ldots, 18$). Replace “30 vertical modes” and “dozens of baroclinic modes” accordingly. All three runs use the nonhydrostatic C++ integrator with six-hour output. Limit the sine and cosine basis description to constant stratification.
- [ ] **Lines 168–179 and 324.** Keep the current streamfunction and its 424 m e-folding depth. Correct the Figure 1 label to $z = -H_e \approx -424\,\mathrm{m}$. The [initializer](simulation-scripts/EddyTideSimulationMinimal.m) uses a 300 m Gaussian width. The initial potential energy peaks near $H_e/\sqrt{2} = 300\,\mathrm{m}$, sampled at 276 m. Replace “half of the vertical decay scale.”
- [ ] **Lines 196–205, 225 and 283.** Use $k_j$ consistently in the $w$ and $\eta$ amplitudes. Keep “first ten baroclinic modes” and the reported surface speeds. Four wavelengths of **mode 1** span the domain. Each mode uses the allowed horizontal wavenumber closest in frequency to $M_2$. Both constant-stratification runs start with the same beam. Only the forced run maintains the ten amplitudes. In Figure 2b, white contours mark a geostrophic speed of 2 cm/s.
- [ ] **Lines 285–289 and 573.** Video S1 shows the northern and southern features around day 300, a distorted tripole by day 400 and further distortion on day 450. Cite the video for day 450. Describe the deep cyclones as visible at 689 m. Retain a claim of maximum expression there only if supported by vertical sections of those features.

## Phase definition and dates

- [ ] **Lines 303, 309 and 552, supplement line 48.** Use the same [phase definition](figure-scripts/computePhaseBoundaries.m) in the text and captions of Figures 4, 9 and S3.

> We estimated the growth rate of geostrophic kinetic energy from its change over 24 hours, advancing the interval in six-hour steps and assigning each rate to the midpoint. Phase II begins when the rate first exceeds 10% of its peak value. Phase III begins when the rate first falls below that threshold after the peak.

| Simulation | Phase II begins (day) | Peak growth (day) | Phase III begins (day) |
|---|---:|---:|---:|
| Constant, initial tide only | 285.75 | 406 | 466.50 |
| Constant, continuously forced | 287.50 | 405.50 | 468.50 |
| Exponential, initial tide only | 427.25 | 560.25 | 597.25 |

- [ ] **Line 309.** Replace the sentence linking the third and fourth columns of Figure 3 to the two phase boundaries. Day 300 is early in Phase II. Day 400 is near peak kinetic energy growth on day 406, well before Phase III.
- [ ] **Lines 343–351.** Figure 6 shows days 0, 286, 466 and 600. Describe the middle snapshots as near the phase transitions. The last saved records before the boundaries are days 285.50 and 466.25.
- [ ] **Lines 545–547.** Replace the claim of earlier, longer instability under continuous forcing. Phase II starts 1.75 days later in the forced run and lasts only 0.25 day longer. Both runs reach about 4.88 times their initial geostrophic kinetic energy.

## Energy, fluxes and tables

- [ ] **Line 303 and supplement line 48.** In Figures 4c and S3c, use the grid mean of $(\partial_z u_g)^2 + (\partial_z v_g)^2$. Remove the vertical velocity term. Normalize panel (a) by initial total energy and panels (b) and (c) by their respective initial values.
- [ ] **Lines 293–307.** Change the potential enstrophy drop from 35% to 29.5%, with the fastest decline near day 479. Squared geostrophic shear peaks at 2.65 times its initial value near day 443. The rounded losses in total, geostrophic and wave energy are already consistent with Figure 4 (1.00%, 1.23% and 0.53%, respectively).
- [ ] **Lines 95, 320, 503–513 and 575.** Describe net wave–eddy exchange as small relative to the conversion. Both kinetic and potential damping contribute to the geostrophic loss. Together they account for about 94% of that loss in the unforced constant-stratification run. The sampled budget does not close exactly. Figure 7 includes the mean density anomaly in geostrophic potential energy and uses a 21-record moving mean for display. Figures 4 and 9 exclude that anomaly from the geostrophic curves.
- [ ] **Lines 517–524 and 558–565.** Replace both table bodies with the values below. [MakeAllFigures](figure-scripts/MakeAllFigures.m) writes the two LaTeX blocks to `figures-unforced/Tables.tex`. Clarify in the caption that [the table script](figure-scripts/Table1_EnergyFluxRMS.m) averages each spectral cell over its phase before computing the RMS across cells. Each boundary record belongs to the new phase.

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

- [ ] **Lines 95, 513, 531, 547 and 575.** In the unforced run the ggg cascade grows about 29-fold from Phase I to II. During Phase II it is about 25 times the ggw cascade in both runs and 391 and 143 times the larger transfer term in the unforced and forced runs, respectively. The forced ggw cascade is only 5.6 times the larger transfer term. Use these ratios from the unrounded fluxes in place of the broad orders-of-magnitude claims.

## Exponential stratification

- [ ] **Line 577 and Figure S3.** Replace the description of continuous forcing, identical initialization and a 390-day delay. The [Figure S3 run](README.md#exponential-stratification-figure-s3) used a 256 × 256 × 28 grid with 18 retained modes ($j = 0, \ldots, 17$). The domain and initial energy partition also changed, so the delay cannot be attributed to stratification alone.

> We repeated the unforced experiment with exponential stratification, $N(z) = N_0 \exp(z/L_N)$, where $N_0 = 6\pi/3600\,\mathrm{s}^{-1}$ and $L_N = 1300\,\mathrm{m}$. We integrated the nonhydrostatic Boussinesq equations for 1,200 days in a 4,000 m deep domain spanning four mode-1 tidal wavelengths (587.49 km) in each horizontal direction. The initial eddy and tidal beam had peak speeds of 10 and 5 cm/s, respectively. The tide comprised baroclinic modes 1–10 and evolved freely after initialization. Phase II began on day 427.25, 141.5 days later than in the unforced constant-stratification run. As in that run, geostrophic potential energy decreased while geostrophic kinetic energy and squared vertical shear increased (Figure S3).

- [ ] **Lines 577 and 581.** Remove the claim of negligible wave–eddy exchange in the exponential case unless a flux budget is added. The [S3 energy curves](figure-scripts/Figure_S3.m) show wave energy falling from 6.74% to 1.40% of initial total energy by day 1,200. They cannot separate transfer from dissipation. Limit the discussion of weak wave dissipation to the unforced constant-stratification run.

## Supplemental files and captions

- [ ] **Supplement lines 31, 38 and 47.** Copy the new `Figure_S1.png`, `Figure_S2.png` and `Figure_S3.png` from `figures-unforced/` into Overleaf’s `Figures/`. All three active paths are missing in this revision. Keep the existing filenames and give the three repeated `\label{fig}` entries unique labels.
- [ ] **Supplement lines 25–39.** Submit the new [videos](movie-scripts/README.md#supplemental-videos) with their matching [poster frames](figure-scripts/MakeMoviePosters.m). Suggested captions follow.

> **Figure S1 (Video S1).** Geostrophic relative vorticity $\zeta_g/f$ at the surface and at approximately 689 m depth in the unforced constant-stratification run. The video shows daily snapshots from days 141 to 600. The still shows day 389.

> **Figure S2 (Video S2).** A three-dimensional cutaway following the anticyclonic core in the same run. Colors show total relative vorticity $\zeta/f$, including the wave and geostrophic components. The video spans days 0–600 at 12-hour intervals. The still shows day 0.

- [ ] **Supplement line 48.** Identify Figure S3 as the 1,200-day exponential run with an initial tide only. Use the shear and growth-rate definitions above and mark Phase II from day 427.25 to day 597.25.

## Checks before submission

- [ ] **Lines 285, 320 and 511.** Verify the separate eddy-only control before retaining the stability claim. Both unforced runs above start with a tide. The control must start with none.
- [ ] **Line 535.** Verify the claimed tenfold dominance of one individual ggw interaction or omit that ranking. The tables report only the combined ggw cascade.
- [ ] **Lines 207, 225 and 581.** [Figure 2b](figure-scripts/Figure2_TidalForcingScatter_IntFreq.m) shows the initial surface field. If retaining “before and at the onset,” distinguish the additional surface calculation from the figure. The minimum $\tilde{\omega}/f$ for mode 10 is 1.037 initially and 0.982 on day 285.75. Proximity to unity alone does not establish a critical-layer interaction.
- [ ] **Lines 268, 603 and 628, and `references.bib`.** Keep the data statement intact. Update `WaveVortexModel` from 4.0.7 to the [WVM 4.4.1 snapshot](https://github.com/JeffreyEarly/OceanKit/tree/cad39bed5910c1a47faa9b089f13db66ad6a1ab1/WaveVortexModel-4.4.1) (September 2026). Record WaveVortexModelDiagnostics 1.0.6 in the methods. Once archived, update `hiron2026-jpo-code` from v1.0.0 to the study-code version and DOI covering these runs, figures and videos.
