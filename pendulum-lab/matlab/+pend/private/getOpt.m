function v = getOpt(s, name, default)
%GETOPT  Field name of the options struct s, or default when it is absent or empty.
%   Shared by the +pend functions that take an opts struct (simulate, maxKick).

if isfield(s, name) && ~isempty(s.(name)), v = s.(name); else, v = default; end
end
