# Internal tides catalyze geostrophic eddy instabilities

This repository contains all the code necessary to run the simulations and recreate the figures in the manuscript.

## Installation

After you clone this repository, you will need to install the [WaveVortexModel](https://wavevortexmodel.org) and the [WaveVortexModel Diagnostics](https://energy-pathways-group.github.io/wave-vortex-model-diagnostics/) Matlab packages.

You must first install the [OceanKit](https://github.com/JeffreyEarly/OceanKit) package manager repository, then install the exact package versions used for this paper:

- `WaveVortexModel` version `4.0.7`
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
mpminstall(matlab.mpm.PackageSpecifier("WaveVortexModel", VersionRange="4.0.7"))
mpminstall(matlab.mpm.PackageSpecifier("WaveVortexModelDiagnostics", VersionRange="1.0.6"))
```

This approach installs the released package snapshots and their dependencies. Run `mpmlist` to check the installed versions.

## Clean verification

Run this command from the repository root with `matlab` on your shell path. If your OceanKit checkout is outside `../OceanKit`, pass its path as the first argument.

```shell
bash verify-eddy-tide.sh
```

The script installs the pinned packages in a temporary MATLAB environment, runs the synthetic tests, and cleans up on exit. It leaves your installed packages and saved path unchanged and runs no simulations.

## Reproducing the manuscript

`simulation-scripts/EddyTideSimulationMinimal.m` is the minimal manuscript
simulation. It defaults to `Nxy = 256`, a 600-day run, quarter-day output, and
the unforced case. The commands below run the unforced and forced simulations,
create diagnostics, and recreate the manuscript figures.

```matlab
repoRoot = "/path/to/JPO2026_EddyTide";
addpath(fullfile(repoRoot,"simulation-scripts"))
addpath(fullfile(repoRoot,"figure-scripts"))

modelOutput = fullfile(repoRoot,"model-output");
figureOutput = fullfile(repoRoot,"figures-unforced");

EddyTideSimulationMinimal(outputDirectory=modelOutput)
EddyTideSimulationMinimal(isForced=true,outputDirectory=modelOutput)

CreateEddyTideDiagnostics(outputDirectory=modelOutput)

MakeAllFigures(figureDataDir=modelOutput,figureFolder=figureOutput)
```

`MakeAllFigures` writes the figures to `figures-unforced` and prints both RMS flux tables in the MATLAB Command Window. The unforced simulation supplies Figures 1 and 3–8 plus Table 1. The forced simulation supplies Figures 2 and 9 plus Table 2.

The manuscript uses the constant-stratification transform. A separate
Boussinesq comparison was used to validate that this simplified reproduction
gives the same result, but it is not required for recreating the paper.

## Simulation movie

See [movie-scripts](movie-scripts/README.md) for the 3D cutaway movie of vertical vorticity. After adding `movie-scripts` to the MATLAB path, run `MakeEddyTideCutawayMovie(frameRate=30)` for the full unforced simulation or `MakeEddyTideCutawayFrame(day=400)` for one still. Defaults include separate wave and geostrophic palettes, soft lighting, Optima typography, continuous anticyclonic tracking, and fixed color ranges of ±0.08 and ±0.12, respectively. The default `outputStride=2` selects 1,201 snapshots at 12-hour intervals, producing a 40.033-second 1920 × 1080 H.264 movie at 30 fps and Quality 95. For final movies, use `outputFormat="png",resolutionScale=2,outputFolder="movie-frames/eddy-tide-sequence-4k"` to render numbered 3840 × 2160 PNGs, then encode in Image2Movie with HEVC, High quality, and 30 fps. Keep the direct MATLAB MP4 path for previews. Current PNGs contain 8 bits per color channel; HEVC Main10 cannot recover precision absent from those source frames. The 12-hour cadence emphasizes eddy evolution and can alias tidal motion. See the [production workflow](movie-scripts/README.md#production-workflow-4k-png-frames-and-image2movie) for commands, metadata, and sampling guidance.
