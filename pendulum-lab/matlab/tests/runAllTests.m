function results = runAllTests()
%RUNALLTESTS  Run the Pendulum Lab MATLAB tests in this folder.
%
%   results = runAllTests()
%
%   Finds its own folder, so it runs from anywhere. The JavaScript simulator
%   has its own test: node tests/test_pendsim.mjs (from the lab folder)

testDir = fileparts(mfilename('fullpath'));
results = runtests(testDir);
disp(table(results));
fprintf('%d passed, %d failed, %d incomplete.\n', ...
    sum([results.Passed]), sum([results.Failed]), sum([results.Incomplete]));
end
