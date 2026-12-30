/*
 * earthworks_fnc_footGap - do two trench sections lie too close together, or across each other?
 * The same measure as in earthworks_fnc_trenchCheck. Params: [strips of one, strips of the other], see earthworks_fnc_trenchFoot
 */
params ["_corr", "_other"];
private _pts = [];
{
    _x params ["_ax", "_ay", "_dx", "_dy", "_l2", "_h"];
    private _len = (sqrt _l2) max 0.01;
    private _n = 1 max ceil (_len / 1.2);
    private _ox = _dy / _len * (_h + 0.8); private _oy = -_dx / _len * (_h + 0.8);
    for "_i" from 0 to _n do {
        private _px = _ax + _dx * _i / _n; private _py = _ay + _dy * _i / _n;
        _pts append [[_px, _py], [_px + _ox, _py + _oy], [_px - _ox, _py - _oy]];
    };
} forEach _corr;
_pts findIf { ([_x#0, _x#1, _other] call earthworks_fnc_corridorDist) < 0.95 } >= 0
