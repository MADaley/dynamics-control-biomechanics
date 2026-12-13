function rootDir = setupPendulumLab()
%SETUPPENDULUMLAB  Add the Pendulum Lab toolkit folders to the MATLAB path.
%
%   rootDir = setupPendulumLab()
%
%   Run once per MATLAB session before using the examples, the app or the
%   tests. The function finds its own location, so the toolkit can live in
%   any folder on any computer. It returns the toolkit root folder. The +pend
%   package is found through the root folder.

rootDir = fileparts(mfilename('fullpath'));
addpath(rootDir, fullfile(rootDir, 'plotting'), fullfile(rootDir, 'apps'));
fprintf('Pendulum Lab toolkit added to the path from:\n  %s\n', rootDir);
end
