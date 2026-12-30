/*
 * earthworks_fnc_workSpot - a place next to a site where a worker is not in the way
 * Params: [root, unit, number of the worker]   Returns: position AGL
 */
params ["_root", "_unit", ["_index", 0]];
// where the others work already
private _others = ((units _unit) select { _x != _unit && {alive _x} && {!isNil { _x getVariable "earthworks_workSpot" }} }) apply { _x getVariable "earthworks_workSpot" };
private _own = {        // the first of these places [metres to go, place] that is 1.4 m away from everybody
    private _k = _this findIf { private _p = _x#1; _others findIf { _x distance2D _p < 1.4 } < 0 };
    private _p = (_this select (if (_k < 0) then { (2 * _index) mod count _this } else { _k }))#1;
    _unit setVariable ["earthworks_workSpot", _p];
    _p
};
private _r = _root getVariable ["earthworks_radius", 2];
private _links = _root getVariable ["earthworks_links", []];
private _def = earthworks_defs get (_root getVariable "earthworks_def");
if ((_def get "type") != "trench") exitWith {
    private _a = _root getDir _unit;
    ([0, 30, -30, 60, -60, 90, -90, 120, -120, 150, -150, 180] apply { private _p = _root getPos [_r + 0.8, _a + _x]; [_p distance2D _unit, _p] }) call _own
};
(_root getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
private _corr = [[_pos, ([_dir, _up] call earthworks_fnc_basis)#1, _up], (earthworks_pieces get (_def get "piece")) get "corridor"] call earthworks_fnc_worldCorridors;
private _levels = (earthworks_pieces get (_def get "piece")) get "endLevels";
{   // the ramps at both ends need room as well
    if ((_levels param [_forEachIndex, 0]) == 1) then { continue };         // (above a tunnel nothing changes)
    ([_root, _forEachIndex] call earthworks_fnc_connectorWorld) params ["_cp", "_cd"];
    _corr pushBack [_cp#0, _cp#1, 4 * sin _cd, 4 * cos _cd, 16, 1];
} forEach _links;
private _spots = [];
for "_a" from 0 to 345 step 15 do {
    for "_d" from 2.6 to (_r + 2.2) step 0.4 do {
        private _p = _root getPos [_d, _a];
        if (([_p#0, _p#1, _corr] call earthworks_fnc_corridorDist) > 2.4) exitWith { _spots pushBack [_p distance2D _unit, _p] };
    };
};
if (_spots isEqualTo []) exitWith { _root getPos [_r + 2, _root getDir _unit] };
_spots sort true;
_spots call _own
