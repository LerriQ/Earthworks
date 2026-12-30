/*
 * earthworks_fnc_aiAhead
 * Does the straight way from one place to another lead across a trench?
 * Params: [from, to, look ahead this many metres, does it start in a trench that he is just leaving?]
 * Returns: metres to the first trench in the way, -1 = none
 */
params ["_a", "_b", ["_max", 40], ["_leaving", false]];
private _l = _a distance2D _b;
if (_l < 0.1) exitWith { -1 };
private _sx = ((_b#0) - (_a#0)) / _l; private _sy = ((_b#1) - (_a#1)) / _l;
private _c = earthworks_cellSize;
private _found = -1;
for "_d" from 0 to (_l min _max) step 0.5 do {
    private _x0 = (_a#0) + _d * _sx; private _y0 = (_a#1) + _d * _sy;
    private _cl = earthworks_cells getOrDefault [[floor (_x0 / _c), floor (_y0 / _c)], []];
    private _hit = _cl isNotEqualTo [] && {([_x0, _y0, _cl#2] call earthworks_fnc_corridorDist) < 0.2};
    if (_leaving) then {
        if (!_hit) then { _leaving = false } else { if (_d > 3) then { _found = _d } };     // that is along the trench, not out of it
    } else {
        if (_hit) then { _found = _d };
    };
    if (_found >= 0) exitWith {};
};
_found
