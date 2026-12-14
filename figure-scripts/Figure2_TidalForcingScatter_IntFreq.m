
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

if any(strcmp("M2-tidal-forcing",wvt.forcingNames))
    MAp = zeros(wvt.spectralMatrixSize);
    m2 = wvt.forcingWithName("M2-tidal-forcing");
    MAp(m2.Ap_indices) = 1;
    for iJ=1:max(wvt.j)
        hs = scatter(wvt.K(MAp ==1 & wvt.J == iJ+1),wvt.j(iJ+1),50); %jump the barotropic term
    end
end
xlim(2*pi./(1e3*[200 15]))
ylim([0,11])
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

text(2*pi./(1e3*175),10.4,'a)','Color',[1 1 1],'FontSize',11)

%% Intrinsic Frequency 

m2 = wvt.forcingWithName("M2-tidal-forcing");
axs(2) = axes('Position',[0.16 0.18 0.75 0.35]);

wvd.iTime = 1;

u_g=wvt.u_g;
v_g=wvt.v_g;

lon = (wvt.x-mean(wvt.x))/1e3;
lat = (wvt.y-mean(wvt.y))/1e3;

UV_g = sqrt(u_g.^2+v_g.^2);

m2Index = length(m2.Ap_indices);
%intrinsicFrequency = wvt.Omega(m2.Ap_indices(m2Index)) - wvt.K(m2.Ap_indices(m2Index))*wvt.u;
intrinsicFrequency_10 = wvt.Omega(m2.Ap_indices(m2Index)) - wvt.K(m2.Ap_indices(m2Index))*wvt.u_g - wvt.L(m2.Ap_indices(m2Index))*wvt.v_g;

m2Index9 = 9;
intrinsicFrequency_9 = wvt.Omega(m2.Ap_indices(m2Index9)) - wvt.K(m2.Ap_indices(m2Index9))*wvt.u_g - wvt.L(m2.Ap_indices(m2Index9))*wvt.v_g;

m2Index8 = 8;
intrinsicFrequency_8 = wvt.Omega(m2.Ap_indices(m2Index8)) - wvt.K(m2.Ap_indices(m2Index8))*wvt.u_g - wvt.L(m2.Ap_indices(m2Index8))*wvt.v_g;

pcolor(lon,lat,(intrinsicFrequency_10(:,:,end)./wvt.f)');%title('Intrinsic Frequency normalized by f','FontSize',15);
shading interp;hold on
contour(lon,lat,(intrinsicFrequency_10(:,:,end)./wvt.f)',[1.1 1.1],'k');
contour(lon,lat,(intrinsicFrequency_9(:,:,end)./wvt.f)',[1.1 1.1],'k--');
contour(lon,lat,(intrinsicFrequency_8(:,:,end)./wvt.f)',[1.1 1.1],'k-.');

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
