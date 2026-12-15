function tests = TestPhaseBoundaries
tests = functiontests(localfunctions);
end

function testSlidingGrowthAndPostPeakCrossing(testCase)
% Daily rates at six-hour intervals are [1 2 0 10 1 0 -20].
% The threshold is 1. Ignore equality, the early dip and the larger decline.
wvd = diagnostics(86400*[30 30 30 30 31 32 30 40 32 32 10]);
[startTime,endTime] = computePhaseBoundaries(wvd);
verifyEqual(testCase,[startTime endTime]/86400,[0.75 1.75])
[rawStart,rawEnd] = computePhaseBoundaries(wvd.t_diag,wvd.diagfile.readVariables("KE_g"));
verifyEqual(testCase,[rawStart rawEnd],[startTime endTime])
end

function testMissingSample(testCase)
wvd = diagnostics(1:10);
wvd.t_diag(5:end) = wvd.t_diag(5:end) + 21600;
verifyError(testCase,@()computePhaseBoundaries(wvd),"JPO2026:InvalidPhaseTimes")
end

function testIncompletePhases(testCase)
verifyError(testCase,@()computePhaseBoundaries(diagnostics(10:-1:1)),"JPO2026:NoKineticEnergyGrowth")
verifyError(testCase,@()computePhaseBoundaries(diagnostics(1:10)),"JPO2026:MissingPhaseIII")
end

function wvd = diagnostics(KE_g)
wvd.wvpath = "synthetic.nc";
wvd.t_diag = (0:numel(KE_g)-1)'*21600;
data.KE_g = KE_g;
wvd.diagfile.readVariables = @(name) data.(name);
end
