function movie = Video_S2(options)
% Render the tracked total-vorticity cutaway for supplemental Video S2.
%
% The cut follows the anticyclonic core while the colors show total
% vertical relative vorticity divided by f. The default movie spans days
% 0–600 at 12-hour intervals, with 1920 × 1080 frames at 30 fps.
% A 30 km Gaussian locates the core through the split in the mode 1–10
% run. The displayed total vorticity is unfiltered.
%
% - Topic: Visualize the simulation
% - Declaration: movie = Video_S2(options)
% - Parameter inputFile: NetCDF file, defaulting to the unforced constant-stratification run
% - Parameter outputFile: MP4 destination, default `movies/Video_S2.mp4`
% - Parameter firstDay: first simulation day to include, default 0
% - Parameter lastDay: last simulation day to include, default 600
% - Parameter outputStride: interval in saved outputs, default 2
% - Parameter resolutionScale: integer scale relative to 1920 × 1080, default 1
% - Parameter coreTrack: optional track from TrackEddyTideAnticyclone for this input file
% - Returns movie: rendering metadata also saved alongside the MP4 in a MAT file
arguments (Input)
    options.inputFile (1,1) string {mustBeFile}
    options.outputFile (1,1) string = fullfile(fileparts(fileparts(mfilename("fullpath"))),"movies","Video_S2.mp4")
    options.firstDay (1,1) double {mustBeFinite,mustBeNonnegative} = 0
    options.lastDay (1,1) double {mustBeNonnegative} = 600
    options.outputStride (1,1) double {mustBeFinite,mustBeInteger,mustBePositive} = 2
    options.resolutionScale (1,1) double {mustBeFinite,mustBeInteger,mustBePositive} = 1
    options.coreTrack (1,1) struct
end
arguments (Output)
    movie (1,1) struct
end

movieArguments = namedargs2cell(options);
movie = MakeEddyTideCutawayMovie(movieArguments{:},colorMode="total",cutMode="geostrophic",smoothingKm=30,frameRate=30);
end
