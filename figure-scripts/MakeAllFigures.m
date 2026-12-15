function MakeAllFigures(options)
% Build all manuscript figures and print and save both RMS flux tables.
%
% The two LaTeX tabular environments are saved in Tables.tex alongside the figures.
%
% - Declaration: MakeAllFigures(options)
% - Parameter figureDataDir: folder containing model output and diagnostics, default `model-output/v4.4.1-mode-one`
% - Parameter figureFolder: output folder for figures, default `figures-unforced/v4.4.1-mode-one`
arguments (Input)
    options.figureDataDir (1,1) string = defaultFigureDataDir()
    options.figureFolder (1,1) string = defaultFigureFolder()
end

figureDataDir = options.figureDataDir; %#ok<NASGU>
figureFolder = options.figureFolder;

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
unforcedTable = tableString;

Figure9_EnergyTimeSeries_a

figureSimulationType = "Forced";
disp("Table 2 (" + figureSimulationType + ")")
Table1_EnergyFluxRMS
tables = ["% Table 1 (Unforced) | GM/yr"; unforcedTable; ""; "% Table 2 (Forced) | GM/yr"; tableString];
writelines(tables,fullfile(figureFolder,"Tables.tex"))

end

function figureDataDir = defaultFigureDataDir()
[scriptFolder,~,~] = fileparts(mfilename("fullpath"));
figureDataDir = string(fullfile(fileparts(scriptFolder),"model-output","v4.4.1-mode-one"));
end

function figureFolder = defaultFigureFolder()
[scriptFolder,~,~] = fileparts(mfilename("fullpath"));
figureFolder = string(fullfile(fileparts(scriptFolder),"figures-unforced","v4.4.1-mode-one"));
end
