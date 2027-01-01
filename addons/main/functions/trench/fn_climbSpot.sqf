/*
 * earthworks_fnc_climbSpot
 * Where somebody in a trench can get out over the edge: the nearest free place on the bank, if possible in the
 * given direction. Params: [unit, heading]   Returns: position ASL or [] (roof above him, everything blocked)
 */
params ["_unit", "_h"];
(getPosASL _unit) params ["_px", "_py", "_pz"];
private _top = ([_px, _py] call earthworks_fnc_origHeight) + 1.6;
// (a net is no roof)
if ((lineIntersectsObjs [[_px, _py, _pz + 1], [_px, _py, _top], _unit]) findIf { !(_x isKindOf "earthworks_up_net_base") } >= 0) exitWith { [] };
private _away = {       // metres from the nearest trench wall, negative = inside
    params ["_x0", "_y0"];
    private _cl = earthworks_cells getOrDefault [[floor (_x0 / earthworks_cellSize), floor (_y0 / earthworks_cellSize)], [[], 0, []]];
    [_x0, _y0, _cl#2] call earthworks_fnc_corridorDist
};
private _best = []; private _cost = 1e9;
for "_a" from 0 to 330 step 30 do {        // 0 = straight ahead
    private _sx = sin (_h + _a); private _sy = cos (_h + _a);
    private _d = 0;
    while { _d < 3 && {([_px + _d * _sx, _py + _d * _sy] call _away) < 0.6} } do { _d = _d + 0.2 };
    // sandbags on the edge: over them as well
    private _g0 = ([_px, _py] call earthworks_fnc_origHeight) + 0.86;
    // (on a bank of earth he comes out on its top)
    if (_d < 3 && {(lineIntersectsObjs [[_px, _py, _g0], [_px + (_d + 0.9) * _sx, _py + (_d + 0.9) * _sy, _g0], _unit]) findIf { _x isKindOf "earthworks_up_par_base" } >= 0}) then { _d = _d + 0.75 };
    private _c = _d + 1 - cos _a;
    if (_d < 3 && {_c < _cost}) then {
        private _to = [_px + _d * _sx, _py + _d * _sy];
        private _g = _to call earthworks_fnc_origHeight;
        // nothing solid may stand on the edge
        private _hits = lineIntersectsSurfaces [[_px, _py, _g + 1], [_to#0, _to#1, _g + 1], _unit, objNull, true, 3, "GEOM", "NONE"];
        if (_hits findIf { !isNull (_x#2) && {!((_x#2) isKindOf "earthworks_model_base")} } < 0) then { _cost = _c; _best = [_to#0, _to#1, _g] };
    };
};
if (_best isEqualTo []) exitWith { [] };
_best params ["_bx", "_by", "_g"];
private _hit = lineIntersectsSurfaces [[_bx, _by, _g + 0.75], [_bx, _by, _g - 0.35], _unit, objNull, true, 1, "ROADWAY", "NONE"];
if (_hit isNotEqualTo []) then { _g = _hit#0#0#2 };
[_bx, _by, _g + 0.03]
