# Eddy-tide simulation scripts

Follow the [native C++ workflow](../README.md#run-the-constant-stratification-experiments) for the forced and unforced constant-stratification simulations. `EddyTideSimulationMinimal(prepareForCpp=true)` writes the initial state and JSON request. Omitting `prepareForCpp` integrates in MATLAB. The defaults are `Nxy=256`, `maxT=600*86400` and `outputInterval=86400/4`.

Use a fresh `outputDirectory` for parameter changes. For constant stratification, pass that directory to `CreateEddyTideDiagnostics(outputDirectory=...)` and `MakeAllFigures(figureDataDir=...)` after integration.

For [Figure S3](../README.md#exponential-stratification-figure-s3), use `EddyTideSimulationMinimal(stratification="exponential",prepareForCpp=true)`. This case defaults to 4,000 m depth and 1,200 days with an initial tide only. Run `Figure_S3` separately after integration.

`EddyTideSimulation.m` is a separate exploratory hydrostatic script with the historical beam indexing.
