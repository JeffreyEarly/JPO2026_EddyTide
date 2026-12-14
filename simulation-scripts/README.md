# Eddy-tide simulation scripts

Follow the [native C++ workflow](../README.md#run-the-mode-one-experiment) for the forced and unforced mode 1–10 simulations. `EddyTideSimulationMinimal(prepareForCpp=true)` writes the initial state and JSON request. Omitting `prepareForCpp` integrates in MATLAB. The defaults are `Nxy=256`, `maxT=600*86400` and `outputInterval=86400/4`.

Use a fresh `outputDirectory` for parameter changes. Pass that directory to `CreateEddyTideDiagnostics(outputDirectory=...)` and `MakeAllFigures(figureDataDir=...)` after integration.

`EddyTideSimulation.m` is a separate exploratory hydrostatic script with the historical beam indexing.
