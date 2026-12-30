/*
 * earthworks_fnc_corridorDist
 * Distance (2D) from a point to the edge of the nearest corridor; negative inside.
 * Params: [x, y, corridors]  corridor = [ax, ay, dx, dy, lengthSqr, halfWidth]
 */
params ["_px", "_py", "_corridors"];
private _best = 1e6;
{
    _x params ["_ax", "_ay", "_dx", "_dy", "_l2", "_h"];
    private _t = 0 max (1 min (((_px - _ax) * _dx + (_py - _ay) * _dy) / _l2));
    private _d = sqrt ((_ax + _t * _dx - _px) ^ 2 + (_ay + _t * _dy - _py) ^ 2) - _h;
    if (_d < _best) then { _best = _d };
} forEach _corridors;
_best
