#!/bin/bash
# From the JPO2026_EddyTide directory, run with bash. The optional first
# argument is the path to OceanKit if it is not a sibling checkout.
set -eu
export JPO_ROOT="$(pwd -P)"
test -f "$JPO_ROOT/figure-scripts/MakeAllFigures.m" || {
    echo 'Run this check from the JPO2026_EddyTide directory.' >&2
    exit 1
}
ocean=$(cd "${1:-$JPO_ROOT/../OceanKit}" && pwd -P)
export JPO_OCEAN="$ocean"
tempbase=$(cd "${TMPDIR:-/tmp}" && pwd -P)
scratch=$(mktemp -d "$tempbase/eddy-tide-check.XXXXXXXX")
readonly scratch
cleanup() {
    # MPM makes its installed package directories read-only. Only change
    # directories inside this run's new temporary tree, following no links.
    cd "$tempbase"
    find "$scratch" -type d -exec chmod u+w {} +
    rm -rf -- "$scratch"
}
trap cleanup EXIT
echo "Temporary check directory: $scratch"
mkdir "$scratch/prefs" "$scratch/addons" "$scratch/work"
export MATLAB_PREFDIR="$scratch/prefs"
export MATLABPATH=
cd "$scratch/work"
cat > verifyEddyTideInstall.m <<'MATLAB'
prefs = string(getenv("MATLAB_PREFDIR"));
assert(string(prefdir) == prefs && fileparts(prefs) == string(fileparts(pwd)), "Preferences are not isolated.")
addons = fullfile(fileparts(prefs),"addons");
s = settings;
s.matlab.addons.InstallationFolder.TemporaryValue = char(addons);
assert(string(s.matlab.addons.InstallationFolder.ActiveValue) == addons, "Add-ons are not isolated.")
restoredefaultpath
assert(isempty(mpmlist), "This session already has packages. Stopping without removing anything.")
assert(isempty(which("WVModel")) && isempty(which("WVDiagnostics")), "A model or diagnostics checkout is already on the path.")

mpmAddRepository("OceanKit",getenv("JPO_OCEAN"),Position="beginning");
names = ["WaveVortexModel","WaveVortexModelDiagnostics"];
versions = ["4.4.1","1.0.6"];
classes = ["WVModel","WVDiagnostics"];
for k = 1:numel(names)
    spec = matlab.mpm.PackageSpecifier(names(k),VersionRange=versions(k));
    mpminstall(spec,Temporary=true,Prompt=false)
end

pkgs = mpmlist;
for k = 1:numel(pkgs)
    assert(startsWith(string(pkgs(k).PackageRoot),addons + filesep), "A package resolved outside the temporary folder.")
    assert(isscalar(pkgs(k).Repository) && string(pkgs(k).Repository.Name) == "OceanKit", "Unexpected package source.")
end
for k = 1:numel(names)
    match = pkgs([pkgs.Name] == names(k));
    assert(isscalar(match) && string(match.Version) == versions(k), "Unexpected version of " + names(k))
    assert(startsWith(string(which(classes(k))),string(match.PackageRoot) + filesep), "Unexpected source of " + classes(k))
    fprintf("Verified %s %s\n",names(k),versions(k))
end
root = string(getenv("JPO_ROOT"));
addpath(fullfile(root,"simulation-scripts"),fullfile(root,"figure-scripts"),fullfile(root,"movie-scripts"))
entries = ["EddyTideSimulationMinimal","CreateEddyTideDiagnostics","MakeAllFigures","computePhaseBoundaries", ...
    "Figure_S3","MakeEddyTideCutawayMovie","Video_S1","Video_S2","MakeMoviePosters"];
for entry = entries
    assert(startsWith(string(which(entry)),root + filesep), "Unexpected or missing script " + entry)
end
figureTests = testsuite(fullfile(root,"figure-scripts","tests"));
movieTests = testsuite(fullfile(root,"movie-scripts","tests"));
assert(~isempty(figureTests) && ~isempty(movieTests),"Expected both figure and movie tests.")
results = run([figureTests movieTests]);
assert(all([results.Passed]),"Synthetic checks did not all pass.")
fprintf("Passed with %d temporary packages and %d synthetic tests.\n",numel(pkgs),numel(results))
MATLAB
matlab -batch "verifyEddyTideInstall"
