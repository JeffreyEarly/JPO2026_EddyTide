% Figure S3. Energy, potential enstrophy and geostrophic squared vertical
% shear in the 4000 m unforced exponential-stratification experiment.
repoRoot = fileparts(fileparts(mfilename("fullpath")));
if ~exist("figureDataDir","var")
    figureDataDir = fullfile(repoRoot,"model-output");
end
if ~exist("figureFolder","var")
    figureFolder = fullfile(repoRoot,"figures-unforced");
end
modelPath = fullfile(figureDataDir,"eddy-tide-exponential.nc");
[seconds,E,Z,shear] = readExponentialSeries(modelPath);
t = seconds/86400;
[t_phaseII,t_phaseIII] = computePhaseBoundaries(seconds,E(:,4));
energy = E/E(1,1);
enstrophy = Z/Z(1);
normalizedShear = shear/shear(1);
assert(all(isfinite([energy enstrophy normalizedShear]),"all"),"Nonfinite Figure S3 data.")
if ~isfolder(figureFolder)
    mkdir(figureFolder)
end
stem = fullfile(figureFolder,"Figure_S3");
save(stem+"-data.mat","t","energy","enstrophy","normalizedShear","E","Z","shear","t_phaseII","t_phaseIII")
series = array2table([t energy enstrophy normalizedShear],VariableNames= ...
    ["day","total","wave","geostrophic","kinetic_g","potential_g","enstrophy","shearSquared_g"]);
writetable(series,stem+".csv")
fprintf("Phase II spans days %.2f to %.2f.\n",t_phaseII/86400,t_phaseIII/86400)
plotSeries(stem,t,energy,enstrophy,normalizedShear,[t_phaseII t_phaseIII]/86400)

function [seconds,E,Z,shear] = readExponentialSeries(modelPath)
% Read only the quantities needed by Figure S3, without computing fluxes.
[wvt,nc] = WVTransform.waveVortexTransformFromFile(char(modelPath),shouldReadOnly=true);
closeFile = onCleanup(@()nc.close());
assert(isa(wvt,"WVTransformBoussinesq") && ~wvt.isHydrostatic && wvt.Lz == 4000)
seconds = nc.readVariables("wave-vortex/t");
seconds = seconds(:);
assert(isequal(seconds,(0:21600:1200*86400)'),"EddyTide:IncompleteExponentialRun","Expected six-hourly records from day 0 through day 1200.")
E = zeros(numel(seconds),5);
Z = zeros(size(seconds));
shear = zeros(size(seconds));
for i = 1:numel(seconds)
    wvt.initFromNetCDFFile(nc,iTime=i);
    assert(wvt.t == seconds(i),"Time mismatch at record %d.",i)
    % Figure 4 uses quadratic potential energy and APV enstrophy.
    E(i,:) = [wvt.totalEnergySpatiallyIntegrated, wvt.totalEnergyOfFlowComponent(wvt.waveComponent), ...
        wvt.geostrophicEnergy, wvt.geostrophicKineticEnergy, wvt.geostrophicPotentialEnergy];
    Z(i) = wvt.exactPotentialEnstrophy;
    % Match the equal-grid-point average in computeEddyTideProfiles.
    uzg = wvt.diffZF(wvt.u_g+wvt.u_mda);
    vzg = wvt.diffZF(wvt.v_g+wvt.v_mda);
    shear(i) = mean(uzg.^2+vzg.^2,"all");
    if mod(i-1,100) == 0
        fprintf("Processed day %.2f of 1200.\n",seconds(i)/86400)
    end
end
end

function plotSeries(stem,t,energy,enstrophy,normalizedShear,phases)
fig = figure(Visible="off",Units="inches",Position=[1 1 5 10],Color="white", ...
    DefaultAxesFontName="Georgia",DefaultAxesFontSize=10,DefaultTextInterpreter="latex", ...
    DefaultLegendInterpreter="latex",DefaultTextFontName="Georgia",DefaultLegendFontName="Georgia");
closeFigure = onCleanup(@()close(fig));
tl = tiledlayout(fig,3,1,TileSpacing="tight",Padding="compact");
axs = gobjects(3,1);
axs(1) = nexttile(tl);
plot(t,energy,LineWidth=2)
legend('Total Energy $\mathcal{E}$','Wave Energy $\mathcal{E}_w$', ...
    'Geostrophic Energy $\mathcal{E}_g$','Geostrophic Kinetic $\mathcal{K}_g$', ...
    'Geostrophic Potential $\mathcal{P}_g$',Location="northwest",NumColumns=2)
ylabel("Normalized Energy")
ylim([0 max(1.4,1.35*max(energy,[],"all"))])

axs(2) = nexttile(tl);
plot(t,enstrophy,LineWidth=2)
legend('Potential Enstrophy $\mathcal{Z}$',Location="southwest")
ylabel("Normalized Enstrophy")
ylim([min(0.61,min(enstrophy)-0.05) max(1.025,max(enstrophy)+0.025)])

axs(3) = nexttile(tl);
plot(t,normalizedShear,Color=[0.9290 0.6940 0.1250],LineWidth=2)
legend("Geostrophic Squared Vertical Shear",Location="northwest")
ylabel("Normalized Squared Vertical Shear")
xlabel("Time (days)")
ylim([min(0.8,min(normalizedShear)-0.05) max(3,1.15*max(normalizedShear))])

for i = 1:3
    xlim(axs(i),[0 t(end)])
    if i < 3
        xticklabels(axs(i),[])
    end
    xline(axs(i),phases,":",Color=0.7*[1 1 1],LineWidth=1,HandleVisibility="off")
    text(axs(i),0.96,0.07,sprintf('(%c)','a'+i-1),Units="normalized",HorizontalAlignment="right")
end
edges = [0 phases t(end)];
labels = ["Phase I","Phase II","Phase III"];
for i = 1:3
    x = mean(edges(i:i+1))/t(end);
    text(axs(2),x,0.58,labels(i),Units="normalized",HorizontalAlignment="center",Color=0.6*[1 1 1])
end
exportgraphics(fig,stem+".png",Resolution=500)
exportgraphics(fig,stem+"-preview.png",Resolution=150)
end
