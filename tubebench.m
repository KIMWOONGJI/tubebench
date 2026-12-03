function app = tubebench(what)
%TUBEBENCH Start tubebench, the transfer impedance tube program (simplest entry point).
%
%   tubebench              % default simulation: 30 mm empty coupler
%   tubebench sim          % empty through coupler, 30 mm
%   tubebench sim_thin_screen.json  % legacy virtual thin-screen experiment
%   tubebench user_config.json  % real instruments with the lab settings
%   tubebench myconf.json  % any configuration file (absolute, or in config/)
%   app = tubebench(...)   % also return the app object (tim.gui.Tubebench)
%
%   Can be called from any current folder once the project folder is on
%   the MATLAB path; it adds the project to the path itself. Windows users
%   can also double-click start_tubebench.bat in the project folder.
%
%   Copyright (c) 2026 Woongji Kim. MIT License (LICENSE in the project folder).

root = fileparts(mfilename('fullpath'));
addpath(root);
cfgDir = fullfile(root, 'config');
if nargin < 1 || isempty(what) || any(strcmpi(what, {'sim', 'simulation', 'virtual'}))
    file = fullfile(cfgDir, 'sim_through.json');
else
    file = what;
    if ~isfile(file), file = fullfile(cfgDir, what); end
    if ~isfile(file)
        error('tubebench:config', 'Configuration file "%s" not found.', what);
    end
end
fprintf('Starting tubebench with %s\n', file);
a = tim.gui.Tubebench(file);
if nargout > 0, app = a; end
end
