loadFigureDefaults;

[t_phaseII, t_phaseIII] = computePhaseBoundaries(wvd);

%%
clear ggg ggw ggw_tx wwg_tx
ggg.flux = wvd.diagfile.readVariables("geostrophic-flux/ggg");
ggw.flux = wvd.diagfile.readVariables("geostrophic-flux/ggw");
ggw_tx.flux = wvd.diagfile.readVariables("geostrophic-flux/ggw_tx");
wwg_tx.flux = wvd.diagfile.readVariables("geostrophic-flux/wwg_tx");

filter_phaseI = @(v) mean(v(:,:,wvd.t_diag<t_phaseII),3);
filter_phaseII = @(v) mean(v(:,:,wvd.t_diag>=t_phaseII & wvd.t_diag<t_phaseIII),3);
filter_phaseIII = @(v) mean(v(:,:,wvd.t_diag>=t_phaseIII),3);

% should we show an rms value? or a max value?
% scalar_val = @(a) mean(sum(a(:).^2)); % mean-square
scalar_val = @(a) sqrt(mean(a(:).^2)); % root-mean-square
% scalar_val = @(a) max(abs(a(:))); % maximum magnitude
% scalar_val = @(a) mean(abs(a(:))); % mean magnitude

inertial_flux_names = ["ggg","ggw","ggw_tx","wwg_tx"];
inertial_flux_fancy_names = ["ggg-cascade","ggw-cascade","ggw-transfer","wwg-transfer"];
tableString = "\begin{tabular}{r|ccc}" + newline;
tableString = tableString + " & phase I & phase II & phase III \\ \hline" + newline;
for iFlux=1:length(inertial_flux_names)
    flux = wvd.diagfile.readVariables("geostrophic-flux/" + inertial_flux_names(iFlux));

    tableString = tableString + inertial_flux_fancy_names(iFlux) + " & ";


    a = filter_phaseI(flux)/wvd.flux_scale;
    flux_rms = scalar_val(a);
    tableString = tableString + string(latexSci(flux_rms)) + " & ";

    a = filter_phaseII(flux)/wvd.flux_scale;
    flux_rms = scalar_val(a);
    tableString = tableString + string(latexSci(flux_rms)) + " & ";

    a = filter_phaseIII(flux)/wvd.flux_scale;
    flux_rms = scalar_val(a);
    tableString = tableString + string(latexSci(flux_rms));
    tableString = tableString + " \\" + newline;
end
tableString = tableString + "\hline" + newline;
tableString = tableString + "\end{tabular}";

disp(tableString)

function value = latexSci(x)
% Round before splitting so a mantissa of 9.97 becomes 1.0 at the next power.
parts = split(compose("%.1e",x),"e");
value = sprintf('$%s \\cdot 10^{%d}$',parts(1),str2double(parts(2)));
end
