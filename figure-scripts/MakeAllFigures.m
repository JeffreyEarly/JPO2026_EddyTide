function MakeAllFigures(options)
% Build all manuscript figures and print both RMS flux tables.
%
% - Declaration: MakeAllFigures(options)
% - Parameter figureDataDir: folder containing model output and diagnostics, default `model-output/v4.4.1-mode-one`
% - Parameter figureFolder: output folder for figures, default `figures-unforced/v4.4.1-mode-one`
arguments (Input)
    options.figureDataDir (1,1) string = defaultFigureDataDir()
    options.figureFolder (1,1) string = defaultFigureFolder()
end

figureDataDir = options.figureDataDir; %#ok<NASGU>
figureFolder = options.figureFolder; %#ok<NASGU>

Figure1_EddySchematic
Figure2_TidalForcingScatter_IntFreq
Figure3_EddySnapshots
Figure4_EnergyTimeSeries
Figure5_EnergyDepthEvolution
Figure6b_EnergySpectra
Figure7_EnergyFluxTimeSeries
Figure8_FluxSpectra

figureSimulationType = "Unforced";
disp("Table 1 (" + figureSimulationType + ")")
Table1_EnergyFluxRMS

Figure9_EnergyTimeSeries_a

figureSimulationType = "Forced";
disp("Table 2 (" + figureSimulationType + ")")
Table1_EnergyFluxRMS

end

function figureDataDir = defaultFigureDataDir()
[scriptFolder,~,~] = fileparts(mfilename("fullpath"));
figureDataDir = string(fullfile(fileparts(scriptFolder),"model-output","v4.4.1-mode-one"));
end

function figureFolder = defaultFigureFolder()
[scriptFolder,~,~] = fileparts(mfilename("fullpath"));
figureFolder = string(fullfile(fileparts(scriptFolder),"figures-unforced","v4.4.1-mode-one"));
end
