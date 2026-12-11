function s = daleyStyle()
% DALEYSTYLE  Prof. Daley's data-viz house style: palette + axis styler (MATLAB).
%
%   s = daleyStyle();  returns a struct with:
%     .col   struct of named colours (Wong/Tol colourblind-safe set, navy primary)
%     .order [7x3] default series colour order (navy, magenta, teal, blue, ...)
%     .markers / .linestyles  redundant-encoding sets (colour is never the only cue)
%     .font  preferred font name (falls back automatically if absent)
%     .apply(ax)  applies the house style to one axes handle
%
%   House-style rules enforced by .apply:
%     * NO box / NO mirrored axes  -> only left + bottom rulers (box off).
%     * NO gridlines               -> grid off.
%     * white background, navy rulers/text, tick direction out.
%   Legends: draw with 'Box','off'. Zero/reference lines and separate-vs-overlaid
%   panels are the caller's choice, drawn only where physically informative.
%
%   Portable: part of the daley-data-vis skill. Kept alongside the study-group
%   activity scripts so every figure matches the lab house style.

    hex = @(r,g,b) [r g b] / 255;
    col = struct( ...
        'navy',      hex( 31, 58,104), ...   % #1f3a68 primary
        'magenta',   hex(170, 68,153), ...   % #AA4499
        'teal',      hex(  0,158,115), ...   % #009E73
        'blue',      hex(  0,114,178), ...   % #0072B2
        'orange',    hex(230,159,  0), ...   % #E69F00
        'purple',    hex(204,121,167), ...   % #CC79A7
        'skyblue',   hex( 86,180,233), ...   % #56B4E9
        'grey',      hex(108,117,125), ...   % #6c757d
        'lightgrey', hex(207,212,220), ...   % #cfd4dc
        'rawgrey',   [0.62 0.62 0.62], ...    % raw / unfiltered trace
        'black',     [0 0 0]);

    order = [col.navy; col.magenta; col.teal; col.blue; col.orange; ...
             col.purple; col.skyblue];

    s = struct();
    s.col        = col;
    s.order      = order;
    s.markers    = {'o','s','^','d','v','p','x'};
    s.linestyles = {'-','--','-.',':','-','--','-.'};
    s.font       = pickFont({'Roboto','Helvetica Neue','Helvetica','Arial'});
    s.apply      = @(ax) applyAxis(ax, col, s.font);
end


function applyAxis(ax, col, font)
    set(ax, 'Box','off', ...              % no mirrored top/right rulers
            'TickDir','out', ...
            'XGrid','off','YGrid','off', ...
            'Color','w', ...
            'XColor',col.navy,'YColor',col.navy, ...
            'LineWidth',1.0, ...
            'FontName',font, ...
            'FontSize',11, ...
            'Layer','top');
    ax.Title.Color   = col.navy;
    ax.XLabel.Color  = col.navy;
    ax.YLabel.Color  = col.navy;
    ax.Title.FontWeight = 'bold';
    lg = get(ax,'Legend');
    if ~isempty(lg), lg.Box = 'off'; lg.TextColor = col.navy; end
end


function f = pickFont(candidates)
    try
        avail = listfonts;
    catch
        f = 'Helvetica'; return;
    end
    for k = 1:numel(candidates)
        if any(strcmpi(avail, candidates{k})), f = candidates{k}; return; end
    end
    f = 'Helvetica';
end
