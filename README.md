# Internal tides catalyze geostrophic eddy instabilities

This branch tests the first ten baroclinic modes ($j=1,\ldots,10$) with [WaveVortexModel v4.4.1](https://github.com/JeffreyEarly/wave-vortex-model/releases/tag/v4.4.1). For the archived modes 2–11 and the accompanying manuscript notes, use [the manuscript branch](https://github.com/JeffreyEarly/JPO2026_EddyTide/tree/fix/manuscript-figure-alignment).

The vertical projection starts at mode zero. The beam now uses row `j+1` for mode `j` and stops at mode 10 so that a small projection residual at mode 12 cannot enter the forcing. The wave field is normalized to the same 5 cm/s peak speed before adding the 10 cm/s eddy. This shifts the whole taper and changes the model version, so a comparison with the archive cannot isolate mode 1 alone.

## Installation

After you clone this repository, you will need to install the [WaveVortexModel](https://wavevortexmodel.org) and the [WaveVortexModel Diagnostics](https://energy-pathways-group.github.io/wave-vortex-model-diagnostics/) Matlab packages.

You must first install the [OceanKit](https://github.com/JeffreyEarly/OceanKit) package manager repository, then install the package versions for this experiment:

- `WaveVortexModel` version `4.4.1`
- `WaveVortexModelDiagnostics` version `1.0.6`

### 1. Package Manager Repository installation

Clone OceanKit
```shell
git clone https://github.com/JeffreyEarly/OceanKit.git
```
from the command-line. Within Matlab, add this folder as an MPM repository,
```matlab
mpmAddRepository("OceanKit", "/path/to/OceanKit")
```

If you already have an old or stale OceanKit repository registered, remove it first:

```matlab
mpmRemoveRepository("OceanKit")
```

### 2. Basic installation

Install the pinned model and diagnostics packages:

```matlab
mpminstall(matlab.mpm.PackageSpecifier("WaveVortexModel", VersionRange="4.4.1"))
mpminstall(matlab.mpm.PackageSpecifier("WaveVortexModelDiagnostics", VersionRange="1.0.6"))
```

This approach installs the released package snapshots and their dependencies. Run `mpmlist` to check the installed versions.

## Clean verification

Run this command from the repository root with `matlab` on your shell path. If your OceanKit checkout is outside `../OceanKit`, pass its path as the first argument.

```shell
bash verify-eddy-tide.sh
```

The script installs the pinned packages in a temporary MATLAB environment, runs the synthetic tests, and cleans up on exit. It leaves your installed packages and saved path unchanged and runs no simulations.

## Run the mode-one experiment

Use MATLAB to initialize the two 256 × 256 × 30 nonhydrostatic cases. Both start with the same tide and eddy. Only the forced case maintains the ten tidal amplitudes. The native C++ runner integrates each case to day 600 with six-hour snapshots. Allow about 47 GiB for the pair before diagnostics.

On Apple silicon, build the matching native runner from the repository root with CMake and the Xcode command-line tools installed.

```shell
git clone --branch v4.4.1 --single-branch https://github.com/JeffreyEarly/wave-vortex-model.git .dependencies/wvm-v4.4.1
.dependencies/wvm-v4.4.1/PortableRuntime/buildWaveVortexRun.sh
```

In MATLAB, start at the eddy-tide repository root. Preparation refuses to replace existing files by default.

```matlab
addpath("simulation-scripts")
EddyTideSimulationMinimal(prepareForCpp=true)
EddyTideSimulationMinimal(isForced=true,prepareForCpp=true)
```

From the repository root, run each request in the shell. Each command appends to its own NetCDF file and writes a JSON report. To resume a closed, incomplete run from its last saved state, repeat its command.

```shell
runner=.dependencies/wvm-v4.4.1/.compiled-backend-cache/runtime-build/wave-vortex-run
out=model-output
"$runner" --request "$out/bottom-generated-tide-unforced-const-N-5cms-wave-10cms-eddy.json"
"$runner" --request "$out/bottom-generated-tide-forced-const-N-5cms-wave-10cms-eddy.json"
```

After both reports show completion, generate the diagnostics, figures and RMS flux tables in MATLAB.

```matlab
addpath("simulation-scripts","figure-scripts")
CreateEddyTideDiagnostics()
MakeAllFigures()
```

All simulations share `model-output/`. Figures and tables go in `figures-unforced/`.

`MakeAllFigures` saves both RMS flux tables in `Tables.tex` alongside the nine figures. Phase boundaries use 24-hour geostrophic kinetic energy growth evaluated every six hours. See the [mode-1 manuscript checklist](MANUSCRIPT_CHANGES_MODE1.md) for the phase dates and corresponding edits.

### Exponential stratification (Figure S3)

The unforced nonhydrostatic case uses a 4,000 m depth and $N(z) = (6\pi/3600)\exp(z/1300)$ with $z$ in meters and $N$ in radians per second. Four mode-1 M2 wavelengths give a 587.49 km square on a 256 × 256 × 28 grid. The same 10 cm/s eddy and 5 cm/s initial tide evolve for 1,200 days. Allow about 45 GiB for the six-hourly output.

Prepare the initial state in MATLAB.

```matlab
addpath("simulation-scripts")
EddyTideSimulationMinimal(stratification="exponential",prepareForCpp=true)
```

Run the C++ request from the repository root.

```shell
.dependencies/wvm-v4.4.1/.compiled-backend-cache/runtime-build/wave-vortex-run --request model-output/eddy-tide-exponential.json
```

After completion, run the separate [Figure S3 script](figure-scripts/Figure_S3.m) in MATLAB. It reads the model output directly and writes `figures-unforced/Figure_S3.png`, its preview and time series.

```matlab
addpath("figure-scripts")
Figure_S3
```

## Simulation movie

For the [supplemental videos](movie-scripts/README.md#supplemental-videos), run `addpath("movie-scripts")` in MATLAB, then `Video_S1` for the two geostrophic vorticity maps or `Video_S2` for the total-vorticity cutaway. Both read the unforced constant-stratification run.

See [movie-scripts](movie-scripts/README.md) for the 3D cutaway movie of vertical vorticity. After adding `movie-scripts` to the MATLAB path, run `MakeEddyTideCutawayMovie(frameRate=30)` for the full unforced simulation or `MakeEddyTideCutawayFrame(day=400)` for one still. Defaults include separate wave and geostrophic palettes, soft lighting, Optima typography, continuous anticyclonic tracking, and fixed color ranges of ±0.08 and ±0.12, respectively. The default `outputStride=2` selects 1,201 snapshots at 12-hour intervals, producing a 40.033-second 1920 × 1080 H.264 movie at 30 fps and Quality 95. For final movies, use `outputFormat="png",resolutionScale=2,outputFolder="movie-frames/eddy-tide-sequence-4k"` to render numbered 3840 × 2160 PNGs, then encode in Image2Movie with HEVC, High quality, and 30 fps. Keep the direct MATLAB MP4 path for previews. Current PNGs contain 8 bits per color channel; HEVC Main10 cannot recover precision absent from those source frames. The 12-hour cadence emphasizes eddy evolution and can alias tidal motion. See the [production workflow](movie-scripts/README.md#production-workflow-4k-png-frames-and-image2movie) for commands, metadata, and sampling guidance.
