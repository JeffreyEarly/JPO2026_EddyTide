function movie = Video_S1(options)
% Render the surface and subsurface geostrophic vorticity for Video S1.
%
% Match the daily frames of EddyTide.mp4. The second panel uses the
% model level nearest the nominal 689 m depth, level 20 on the 30-point
% grid. The MAT file records the sampled depths and times.
%
% - Declaration: movie = Video_S1(options)
% - Parameter inputFile: NetCDF file, defaulting to the unforced constant-stratification run
% - Parameter outputFile: MP4 destination, default `movies/Video_S1.mp4`
% - Parameter firstDay: first whole simulation day, default 141
% - Parameter lastDay: last whole simulation day, default 600
% - Returns movie: rendering metadata also saved alongside the MP4
arguments (Input)
    options.inputFile (1,1) string {mustBeFile} = defaultInputFile()
    options.outputFile (1,1) string = fullfile(fileparts(fileparts(mfilename("fullpath"))),"movies","Video_S1.mp4")
    options.firstDay (1,1) double {mustBeInteger,mustBeNonnegative} = 141
    options.lastDay (1,1) double {mustBeInteger,mustBeNonnegative} = 600
end
arguments (Output)
    movie (1,1) struct
end

[folder,name,ext] = fileparts(options.outputFile);
if ~strcmpi(ext,".mp4")
    error("EddyTide:MovieExtension","The MPEG-4 output filename must end in .mp4.")
end
partialFile = fullfile(folder,name+".partial.mp4");
metadataFile = fullfile(folder,name+".mat");
if any(isfile([options.outputFile partialFile metadataFile]))
    error("EddyTide:MovieExists","An output already exists for %s. Choose a new outputFile.",options.outputFile)
end

time = ncread(options.inputFile,"/wave-vortex/t");
days = (options.firstDay:options.lastDay)';
[present,indices] = ismember(days*86400,time);
if isempty(days) || ~all(present)
    error("EddyTide:MissingMovieDays","Video S1 requires a saved output at each requested whole day.")
end
[wvt,ncfile] = WVTransform.waveVortexTransformFromFile(options.inputFile,iTime=indices(1),shouldReadOnly=true);
closeFile = onCleanup(@()ncfile.close());
[~,levels] = min(abs(wvt.z(:)-[0 -689]),[],1);
if any(abs(wvt.z(levels(:))-[0;-689]) > 1)
    error("EddyTide:MissingMovieDepth","Video S1 requires levels within 1 m of the surface and 689 m depth.")
end

resolution = [652 1080];
limits = [0.15 0.15/4];
[fig,maps,dayLabels] = makePanels(wvt,resolution,limits);
closeFigure = onCleanup(@()close(fig));
if strlength(folder) > 0 && ~isfolder(folder)
    mkdir(folder)
end
writer = VideoWriter(partialFile,"MPEG-4");
writer.FrameRate = 30;
writer.Quality = 95;
open(writer)
closeWriter = onCleanup(@()close(writer));
for i = 1:numel(indices)
    if i > 1
        % Only the balanced coefficients enter the geostrophic velocities.
        wvt.A0 = reshape(ncfile.readVariablesAtIndexAlongDimension('t',indices(i),'A0'),wvt.spectralMatrixSize);
        wvt.t = time(indices(i));
    end
    ug = wvt.u_g;
    vg = wvt.v_g;
    for panel = 1:2
        k = levels(panel);
        zeta = (wvt.diffX(vg(:,:,k))-wvt.diffY(ug(:,:,k)))/wvt.f;
        maps(panel).CData = zeta.';
        dayLabels(panel).String = sprintf("t = %d days",days(i));
    end
    rgb = print(fig,"-RGBImage","-r100");
    assert(isequal(size(rgb),[1080 652 3]),"EddyTide:MovieFrameSize","Expected a 652-by-1080 RGB frame.")
    writeVideo(writer,rgb)
    if mod(i,50) == 0 || i == numel(indices)
        fprintf("Video S1 frame %d of %d, day %d.\n",i,numel(indices),days(i))
    end
end
clear closeWriter
movefile(partialFile,options.outputFile)
movie = struct(inputFile=options.inputFile,outputFile=options.outputFile,metadataFile=metadataFile, ...
    indices=indices,days=days,frameCount=numel(days),frameRate=30,durationSeconds=numel(days)/30, ...
    resolution=resolution,zMeters=wvt.z(levels),colorLimits=limits,colorMode="geostrophic");
save(metadataFile,"movie")
end

function [fig,maps,dayLabels] = makePanels(wvt,resolution,limits)
% Use the portrait layout and two independent color scales of Video S1.
fig = figure(Visible="off",WindowStyle="normal",Color="white",Units="pixels", ...
    Position=[30 30 resolution],PaperUnits="inches",PaperPosition=[0 0 resolution/100],PaperSize=resolution/100);
colormap(fig,WVDiagnostics.crameri("broc"))
maps = gobjects(2,1);
dayLabels = gobjects(2,1);
depthLabels = ["z = 0 m","z = -689 m"];
ticks = {[-0.1 0 0.1],[-0.02 0 0.02]};
for i = 1:2
    bottom = 3+(2-i)*543;
    position = [3 bottom 531 531]./[resolution resolution];
    ax = axes(fig,Units="normalized",Position=position);
    maps(i) = imagesc(ax,zeros(wvt.Ny,wvt.Nx),Interpolation="bilinear");
    set(ax,YDir="normal",XTick=[],YTick=[],Box="on",Layer="top",CLim=[-1 1]*limits(i))
    cb = colorbar(ax,Location="eastoutside",Ticks=ticks{i},FontName="Georgia",FontSize=11);
    cb.Label.String = 'Relative Vorticity $\zeta/f_0$';
    cb.Label.Interpreter = "latex";
    cb.Units = "normalized";
    cb.Position = [547 bottom 30 531]./[resolution resolution];
    ax.Position = position;
    text(ax,0.048,0.955,depthLabels(i),Units="normalized",FontName="Georgia",FontSize=12)
    dayLabels(i) = text(ax,0.717,0.955,"",Units="normalized",FontName="Georgia",FontSize=12);
end
end

function path = defaultInputFile()
repoRoot = fileparts(fileparts(mfilename("fullpath")));
path = fullfile(repoRoot,"model-output","bottom-generated-tide-unforced-const-N-5cms-wave-10cms-eddy.nc");
end
