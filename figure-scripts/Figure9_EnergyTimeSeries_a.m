%MakeEnergyTimeSeries

figureSimulationType = "Forced";
loadFigureDefaults;

[t_phaseII, t_phaseIII] = computePhaseBoundaries(wvd);

% Total energy and enstrophy over time

[E_g,KE_g,PE_g,E_mda,E_w,E_io,ke,pe_quad,ape] = wvd.diagfile.readVariables('E_g','KE_g','PE_g','E_mda','E_w','E_io','ke','pe_quadratic','ape');
[Z_quad,Z_apv] = wvd.diagfile.readVariables('enstrophy_quadratic','enstrophy_apv');
t = wvd.t_wv/86400;

totalEnergy = ke + pe_quad;
totalEnergy_ape = ke + ape;

clear ugz vgz wgz

EddyTideProfiles = computeEddyTideProfiles(wvd);
shsg = EddyTideProfiles.shsg;
shsw = EddyTideProfiles.shsw;
svsw = EddyTideProfiles.svsw;
shear_g = squeeze(mean(shsg,[1 2]));
shear_w = squeeze(mean(shsw+svsw,[1 2]));
shear_t = shear_g + shear_w;

figure(WindowStyle="normal")
plot(t,[totalEnergy E_w E_g KE_g PE_g]./totalEnergy(1), 'LineWidth', 2);
hleg=legend('Total Energy $\mathcal{E}$','Wave Energy $\mathcal{E}_w$',...
    'Geostrophic Energy $\mathcal{E}_g$',...
    'Geostrophic Kinetic $\mathcal{K}_g$',...
    'Geostrophic Potential $\mathcal{P}_g$',...
    'Location','northoutside','NumColumns', 2);
if strcmp(simul_type,"Unforced")
    ylim([0 1.4])
elseif strcmp(simul_type,"Forced")
    ylim([0 2.0])
end

ylabel('Normalized Energy')

xlabel('Time (days)')

xlim([0 maxDays])
h = xline(t_phaseII/86400,":",Color=0.7*[1 1 1],LineWidth=1); h.Annotation.LegendInformation.IconDisplayStyle = 'off';
h = xline(t_phaseIII/86400,":",Color=0.7*[1 1 1],LineWidth=1); h.Annotation.LegendInformation.IconDisplayStyle = 'off';

phaseEdges = [0 t_phaseII/86400 t_phaseIII/86400 maxDays];
labels = ["Phase I","Phase II","Phase III"];
for iPhase = 1:3
    text(mean(phaseEdges(iPhase:iPhase+1)),1.86,labels(iPhase),HorizontalAlignment="center",Color=0.45*[1 1 1])
end

set(gcf,'Units','inches')
set(gcf,'Position',[1 1 5 3.9])
drawnow
exportgraphics(gcf,figureFolder + "/" + "Figure9_EnergyTimeSeries_a_"+simul_type+".png",Resolution=500)
