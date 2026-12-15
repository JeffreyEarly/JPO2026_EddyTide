function MakeMoviePosters(options)
% Export Figures S1 and S2 at the movies' native resolution.
%
% Match simulation days in the MAT files written by Video_S1 and Video_S2.
% The indices in movie.indices refer to the model file, not the MP4.
%
% - Declaration: MakeMoviePosters(options)
% - Parameter movieFolder: folder with the MP4 and MAT pairs, default `movies`
% - Parameter figureFolder: destination for the two PNGs, default `figures-unforced`
arguments
    options.movieFolder (1,1) string = fullfile(fileparts(fileparts(mfilename("fullpath"))),"movies")
    options.figureFolder (1,1) string = fullfile(fileparts(fileparts(mfilename("fullpath"))),"figures-unforced")
end

days = [389 0];
frames = cell(1,2);
for i = 1:2
    stem = fullfile(options.movieFolder,"Video_S"+i);
    data = load(stem+".mat","movie");
    index = find(data.movie.days == days(i));
    if ~isscalar(index)
        error("EddyTide:MissingPosterDay","Expected exactly one frame for day %d in %s.",days(i),stem)
    end
    video = VideoReader(stem+".mp4");
    if video.NumFrames ~= numel(data.movie.days) || ~isequal([video.Width video.Height],data.movie.resolution)
        error("EddyTide:PosterMetadataMismatch","Check the MP4 and MAT file pairing for %s.",stem)
    end
    frames{i} = read(video,index);
    fprintf("Figure S%d uses frame %d of %d, day %d.\n",i,index,video.NumFrames,days(i))
end

if ~isfolder(options.figureFolder)
    mkdir(options.figureFolder)
end
for i = 1:2
    imwrite(frames{i},fullfile(options.figureFolder,"Figure_S"+i+".png"))
end
end
