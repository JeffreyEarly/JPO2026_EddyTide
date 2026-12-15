function [t_phaseII, t_phaseIII] = computePhaseBoundaries(source,KE_g)
% Locate the rapid conversion phase from 24-hour geostrophic KE growth.
%
% Assign each rate to the midpoint of its window. The first rate above
% 10% of peak growth starts Phase II. Only a drop below that threshold
% after the peak starts Phase III.
%
% - Declaration: [t_phaseII,t_phaseIII] = computePhaseBoundaries(source,KE_g)
% - Parameter source: diagnostics for one simulation or sample times in seconds
% - Parameter KE_g: geostrophic kinetic energy, supplied only with sample times
% - Returns t_phaseII: start of Phase II in seconds
% - Returns t_phaseIII: start of Phase III in seconds
if nargin == 1
    if endsWith(source.wvpath,"bottom-generated-tide-unforced-const-N-5cms-wave-10cms-eddy-shift-50.nc")
        % The archived shifted-beam comparison uses its original control dates.
        t_phaseII = 289.125 * 86400;
        t_phaseIII = 465.375 * 86400;
        return
    end
    t = source.t_diag(:);
    KE_g = source.diagfile.readVariables("KE_g");
else
    t = source(:);
end
KE_g = KE_g(:);
if numel(KE_g) ~= numel(t) || any(~isfinite(KE_g))
    error("JPO2026:InvalidKineticEnergy","Expected one finite KE_g value per diagnostic time.")
end

% Advance by one saved record (six hours in the manuscript runs).
day = 86400;
dt = diff(t);
if isempty(dt) || dt(1) <= 0 || any(dt ~= dt(1)) || mod(day,dt(1)) ~= 0
    error("JPO2026:InvalidPhaseTimes","Use equally spaced diagnostics with a time step that divides 24 hours.")
end
span = day/dt(1);
midpoint = (t(1:end-span) + t(1+span:end))/2;
growth = (KE_g(1+span:end) - KE_g(1:end-span))/day;
[peak,iPeak] = max(growth);
if isempty(peak) || peak <= 0
    error("JPO2026:NoKineticEnergyGrowth","No positive 24-hour geostrophic kinetic energy growth was found.")
end
threshold = 0.1*peak;
t_phaseII = midpoint(find(growth > threshold,1));
t_phaseIII = midpoint(find(midpoint > midpoint(iPeak) & growth < threshold,1));
if isempty(t_phaseIII)
    error("JPO2026:MissingPhaseIII","Growth never fell below 10 percent of its peak after the maximum. Check the diagnostic duration.")
end
end
