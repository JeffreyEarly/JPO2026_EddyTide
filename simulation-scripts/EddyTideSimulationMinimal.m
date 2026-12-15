function [model,wvt,filename] = EddyTideSimulationMinimal(options)
% Run the minimal eddy-tide simulation.
%
% EddyTideSimulationMinimal is a minimal version of `EddyTideSimulation.m`.
% The forced and unforced runs start from the same `A0`, `Ap`, and `Am`
% coefficients; the forced case only adds `WVFixedAmplitudeForcing` during
% time stepping.
%
% The wave-forcing is from the discrete semidiurnal spectrum. Let
%
% $$\omega_{M2} = \frac{2\pi}{T_{M2}}.$$
%
% For each baroclinic mode $$1 \le j \le 10$$ with an undamped `l = 0`
% coefficient, the function selects the single spectral mode $$(k_j,0,j)$$
% that minimizes
%
% $$\left| \Omega(k,0,j) - \omega_{M2} \right|.$$
%
% The vertical modal weights come from projecting the bottom-localized
% taper onto the rigid-lid vertical basis,
%
% $$a_j = \int_{-L_z}^{0} F_j(z)\,T(z)\,\mathrm{d}z,$$
%
% using `wvt.FMatrix` for constant stratification and the wavenumber-dependent
% `wvt.FwMatrix(kMode,0)` for exponential stratification. The
% initialized tide uses `Ap(k_j,0,j) = A a_j`, with `A` chosen so that the
% resulting maximum horizontal velocity equals `u0_wave`.
%
% To prepare the unforced simulation for the C++ runner:
%
% ```matlab
% EddyTideSimulationMinimal(prepareForCpp=true)
% EddyTideSimulationMinimal(stratification="exponential",prepareForCpp=true)
% ```
%
% To prepare the matching forced simulation:
%
% ```matlab
% EddyTideSimulationMinimal(isForced=true,prepareForCpp=true)
% ```
%
% For C++ restarts, run the existing JSON request again. MATLAB integration
% resumes from the last saved state unless `shouldOverwriteExisting` is true.
%
% - Declaration: [model,wvt,filename] = EddyTideSimulationMinimal(options)
% - Parameter Nxy: horizontal grid resolution, default `256`
% - Parameter latitude: latitude in degrees, default `45`
% - Parameter stratification: `"constant"` (2000 m, default) or `"exponential"` (4000 m)
% - Parameter isForced: whether to apply fixed-amplitude M2 forcing, default `false`
% - Parameter prepareForCpp: write day zero and a native run request, default `false`
% - Parameter maxT: final time in seconds, default 600 days for constant and 1200 days for exponential stratification
% - Parameter u0Wave: initial maximum wave velocity in m/s, default `0.05`
% - Parameter outputInterval: NetCDF output interval in seconds, default `86400/4`
% - Parameter shouldOverwriteExisting: overwrite existing output instead of restarting it, default `false`
% - Parameter outputDirectory: output folder, default `model-output`
% - Parameter tideBeamShiftFraction: beam shift as a fraction of the mode-one wavelength, default `0`
% - Returns model: prepared or integrated `WVModel`
% - Returns wvt: initialized nonhydrostatic transform
% - Returns filename: generated NetCDF output filename
arguments (Input)
    options.Nxy (1,1) double {mustBeInteger,mustBePositive} = 256
    options.latitude (1,1) double {mustBeFinite} = 45
    options.stratification (1,1) string {mustBeMember(options.stratification,["constant","exponential"])} = "constant"
    options.isForced (1,1) logical = false
    options.prepareForCpp (1,1) logical = false
    options.maxT (1,1) double {mustBePositive}
    options.u0Wave (1,1) double {mustBePositive} = 0.05
    options.outputInterval (1,1) double {mustBePositive} = 86400/4
    options.shouldOverwriteExisting (1,1) logical = false
    options.outputDirectory (1,1) string = defaultOutputDirectory()
    options.tideBeamShiftFraction = 0.0
end
arguments (Output)
    model WVModel
    wvt WVTransform
    filename string
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Initialize the wave model
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

Nxy = options.Nxy;
lat = options.latitude;
isForced = options.isForced;
isExponential = options.stratification == "exponential";
u0_wave = options.u0Wave;
outputInterval = options.outputInterval;
shouldOverwriteExisting = options.shouldOverwriteExisting;
U = 0.10; % eddy speed, m/s

if isExponential
    N0 = 6*pi/3600;
    Lz = 4000;
    N2 = @(z) N0^2*exp(2*z/1300);
    maxT = 1200*86400;
else
    N0 = sqrt(2e-5);
    Lz = 2000;
    N2 = @(z) N0*N0*ones(size(z));
    maxT = 600*86400;
end
if isfield(options,"maxT")
    maxT = options.maxT;
end
outputDirectory = options.outputDirectory;

if ~isfolder(outputDirectory)
    mkdir(outputDirectory)
end

runType = "unforced";
if isForced
    runType = "forced";
end
shiftSuffix = "";
if options.tideBeamShiftFraction ~= 0
    shiftSuffix = sprintf("-shift-%d",round(100*options.tideBeamShiftFraction));
end
if isExponential && ~isForced && u0_wave == 0.05 && options.tideBeamShiftFraction == 0
    filename = "eddy-tide-exponential.nc";
else
    profile = "const";
    if isExponential
        profile = "exp";
    end
    filename = sprintf("bottom-generated-tide-%s-%s-N-%dcms-wave-%dcms-eddy%s.nc",runType,profile,round(100*u0_wave),round(100*U),shiftSuffix);
end
filename = fullfile(outputDirectory,filename);
if isfile(filename) && ~shouldOverwriteExisting
    if options.prepareForCpp
        error("EddyTide:ExistingOutput","%s already exists. Resume with its JSON request or choose a new directory.",filename)
    end
    model = WVModel.modelFromFile(filename);
    wvt = model.wvt;
    model.integrateToTime(maxT);
    return
end

% Here we find the wavelength of the semidiurnal tide, and use that to set
% the model domain size.
M2Period = 12.420602*3600; % M2 tidal period, s
im = InternalModesWKBSpectral(N2=N2,zIn=[-Lz 0],latitude=lat);
[~,~,~,k_sd] = im.ModesAtFrequency(2*pi/(M2Period));
L_sd = (2*pi/k_sd(1));
Lxy = 4*L_sd;
Nz = WVStratification.verticalResolutionForHorizontalResolution(Lxy,Lz,Nxy,N2Function=N2,latitude=lat);
if isExponential
    wvt = WVTransformBoussinesq([Lxy Lxy Lz],[Nxy Nxy Nz],N2Function=N2,latitude=lat);
else
    wvt = WVTransformConstantStratification([Lxy Lxy Lz],[Nxy Nxy Nz],N0=N0,latitude=lat);
end

wvt.addForcing(WVAdaptiveDamping(wvt));
svv = wvt.forcingWithName("adaptive damping");

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Select a subset of the semi-diurnal waveband where L = 0, and is outside
% the damping region.
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% The taper is the second derivative of a Gaussian, which gives the
% bottom-enhanced vertical structure used to set the modal weights.
wvt.removeAll;
L = 500; % sets the scale of how "tight" the beam is.
taper = 0.10*(1-2*((wvt.z+wvt.Lz)/L).^2) .* exp(-((wvt.z+wvt.Lz)/L).^2);
if ~isExponential
    taperJ = wvt.FMatrix*taper;
end
for iJ = 1:10
    candidates = wvt.L == 0 & wvt.J == iJ;
    if isExponential
        candidates = candidates & wvt.K > 0;
    else
        candidates = candidates & wvt.Kh < svv.k_damp & wvt.J < svv.j_damp;
    end
    indices = find(candidates);
    if isempty(indices)
        assert(~isExponential,"EddyTide:MissingMode","Grid cannot resolve mode %d.",iJ)
        continue
    end
    [~,nearest] = min(abs(wvt.Omega(indices)-2*pi/M2Period));
    idx = indices(nearest);
    if isExponential
        % Fail if the nearest M2 harmonic is damped instead of detuning it.
        assert(wvt.Kh(idx) < svv.k_damp && iJ < svv.j_damp, ...
            "EddyTide:DampedMode","Mode %d reaches the damping threshold.",iJ)
        [~,col] = ind2sub(wvt.spectralMatrixSize,idx);
        taperJ = wvt.FwMatrix(wvt.kMode_wv(col),0)*taper;
    end
    % The first row of each projection is the barotropic mode (j = 0).
    wvt.Ap(idx) = taperJ(iJ+1);
end

wvt.Ap = u0_wave*wvt.Ap/wvt.uvMax; % renormalize the total amplitude we want
if isExponential
    assert(isequal(sort(wvt.J(wvt.Ap ~= 0)),(1:10)') && ~any(wvt.Am,"all"))
    assert(abs(wvt.uvMax-u0_wave) < 1e-12,"Incorrect initial wave speed.")
end
wvt.Ap = wvt.Ap .* exp(-1i*wvt.K*(options.tideBeamShiftFraction*L_sd));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Add the eddy
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Consider a "shallow eddy" where the density anomaly sits close to the
% surface. This example was constructed in Early, Hernández-Dueñas, Smith,
% and Lelong (2024), https://arxiv.org/abs/2403.20269

x0 = Lxy/2;
y0 = Lxy/2;

Le = 80e3;
He = 300;

H = @(z) exp(-(z/He/sqrt(2)).^2 );
F = @(x,y) exp(-((x-x0)/Le).^2 -((y-y0)/Le).^2);
% Preserve the order of operations used for each saved initial state.
if isExponential
    meanF = pi*Le^2/Lxy^2;
else
    meanF = pi*Le*Le/(wvt.Lx*wvt.Ly);
end
psi = @(x,y,z) U*(Le/sqrt(2))*exp(1/2)*H(z).*(F(x,y)-meanF);

wvt.addGeostrophicStreamfunction(psi);

wvt.A0(wvt.Kh > svv.k_damp) = 0;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Add the forcing, if appropriate
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if isForced
    force = WVFixedAmplitudeForcing(wvt,name="M2-tidal-forcing");
    force.setWaveForcingCoefficients(wvt.Ap,wvt.Am);
    wvt.addForcing(force);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Initialize the model
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

model = WVModel(wvt);
output = model.createNetCDFFileForModelOutput(filename,outputInterval=outputInterval,shouldOverwriteExisting=shouldOverwriteExisting);
if options.prepareForCpp
    closeModel = onCleanup(@()model.closeNetCDFFile());
    output.outputTimesForIntegrationPeriod(0,maxT);
    output.writeTimeStepToOutputFile(0);
    clear closeModel
    [folder,stem] = fileparts(filename);
    WVModel.writePortableRunRequest(fullfile(folder,stem+".json"),stem+".nc",finalTime=maxT);
    return
end
model.integrateToTime(maxT);

end

function outputDirectory = defaultOutputDirectory()
[scriptFolder,~,~] = fileparts(mfilename("fullpath"));
outputDirectory = string(fullfile(fileparts(scriptFolder),"model-output"));
end
