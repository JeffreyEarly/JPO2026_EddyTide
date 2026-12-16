
%MakeTidalForcingScatter

figureSimulationType = "Forced";
loadFigureDefaults;
Ue = -10/100;

% Compute the intrinsic frequency of the wave modes
%frequencies = wvt.transformToKLAxes(wvt.Omega);
%frequenciesKJ = squeeze(frequencies(:,wvt.lAxis==0,:));
frequenciesKJ = 1.4052e-04*ones(256,19);
intrinsicFrequenciesKJ = frequenciesKJ - wvt.kAxis*abs(Ue);

figure(WindowStyle="normal")
set(gcf,'Units','inches')
set(gcf,'Position',[1 1 4.2 7])

% Shared colormap
%colormap(cmocean('-ice'))

axs = gobjects(2,1);

% Manually positioned axes 
axs(1) = axes('Position',[0.16 0.62 0.75 0.35]);

%centeredPcolor(wvt.kAxis,wvt.j,intrinsicFrequenciesKJ.'/wvt.f); hold on
% contour(wvt.kAxis,wvt.j,intrinsicFrequenciesKJ.'/wvt.f,(0:.1:1),...
%     'color',lowcontourcolor,'LineWidth',0.5);
% contour(wvt.kAxis,wvt.j,intrinsicFrequenciesKJ.'/wvt.f,(1.1:.1:2),...
%     'color',highcontourcolor,'LineWidth',0.5);
pcolor(wvt.kAxis,wvt.j,intrinsicFrequenciesKJ.'/wvt.f); shading interp;hold on
[C1,h1] = contour(wvt.kAxis,wvt.j,intrinsicFrequenciesKJ.'/wvt.f,(0:.1:1),...
    'k','LineWidth',0.5);
[C2,h2] = contour(wvt.kAxis,wvt.j,intrinsicFrequenciesKJ.'/wvt.f,(1.1:.1:2),...
    'w','LineWidth',0.5);

clabel(C1,h1,'Color','k','FontSize',7.5);
clabel(C2,h2,'Color','w','FontSize',7.5);

m2 = wvt.forcingWithName("M2-tidal-forcing");
% J gives physical mode numbers, with j = 0 for the barotropic mode.
[forcedModes,order] = sort(wvt.J(m2.Ap_indices),"descend");
forcedIndices = m2.Ap_indices(order);
scatter(wvt.K(forcedIndices),forcedModes,50);
xlim(2*pi./(1e3*[200 15]))
ylim([0,forcedModes(1)+1])
% xlim(2*pi./(1e3*[-15 15]))
%ylim([0,max(wvt.j)])
xlabel('Horizontal wavelength (km)')
ylabel('Vertical mode number')
set(gca,'TickDir','Out')

%Used to put nice labels on the x-axis
%ticks_x = [-15;-20;-30;-50;-200;200;50;30;20;15];
ticks_x = [200;50;30;20;15];
labels_x = cell(length(ticks_x),1);
for i=1:length(ticks_x)
    labels_x{i} = sprintf('%.0f',ticks_x(i));
end
ticks_x = 2*pi./(1e3*ticks_x);
xticks(ticks_x),xticklabels(labels_x)
clim([1 1.3])

text(2*pi./(1e3*175),forcedModes(1)+0.4,'a)','Color',[1 1 1],'FontSize',11)

%% Intrinsic Frequency 

axs(2) = axes('Position',[0.16 0.18 0.75 0.35]);

wvd.iTime = 1;

u_g=wvt.u_g;
v_g=wvt.v_g;

lon = (wvt.x-mean(wvt.x))/1e3;
lat = (wvt.y-mean(wvt.y))/1e3;

UV_g = sqrt(u_g.^2+v_g.^2);

% For the Ap phase k*x + l*y + Omega*t, the Doppler terms enter with a plus sign.
intrinsicFrequency = zeros(wvt.Nx,wvt.Ny,3);
for iMode = 1:3
    idx = forcedIndices(iMode);
    intrinsicFrequency(:,:,iMode) = (wvt.Omega(idx) + wvt.K(idx)*u_g(:,:,end) + wvt.L(idx)*v_g(:,:,end))/wvt.f;
end

pcolor(lon,lat,intrinsicFrequency(:,:,1)');
shading interp;hold on
contour(lon,lat,intrinsicFrequency(:,:,1)',[1.1 1.1],'k');
contour(lon,lat,intrinsicFrequency(:,:,2)',[1.1 1.1],'k--');
contour(lon,lat,intrinsicFrequency(:,:,3)',[1.1 1.1],'k-.');

contour(lon,lat,UV_g(:,:,end)',[0.02 0.02],'w')
xlabel('x (km)')
ylabel('y (km)')
xlim([-200 200]);ylim([-200 200]);

axpos=get(gca,'position');
colormap(sequentialcolormap)
hc=colorbar('southoutside');
hc.Label.Interpreter = 'latex'; %Not possible to set default value
hc.Label.String = 'Normalized Wave Intrinsic Frequency $\tilde\omega/f$';
hc.Label.FontSize = 10
clim([1 1.3])

pos=get(hc,'position');
set(hc,'position',[pos(1)+0.025 pos(2)-0.15 pos(3)-0.05 pos(4)])
text(-190,180,'b)','Color',[1 1 1],'FontSize',11)

exportgraphics(gcf,figureFolder + "/" + "Figure2_TidalForcingScatter_v2.png",Resolution=500)
