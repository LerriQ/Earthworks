/* earthworks_fnc_deployIn - is this soldier inside that hideout (rooms and stairs)? Params: [unit, site] */
params ["_unit", "_root"];
if (isNull _root || {_unit distance2D _root > (_root getVariable ["earthworks_radius", 2]) + 4}) exitWith { false };
private _def = earthworks_defs getOrDefault [_root getVariable ["earthworks_def", ""], createHashMap];
private _rooms = (earthworks_pieces getOrDefault [_def getOrDefault ["piece", ""], createHashMap]) getOrDefault ["rooms", []];
if (_rooms isEqualTo []) exitWith { true };         // something that stands on the ground
(_root getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
(getPosASL _unit) params ["_px", "_py", "_pz"];
([_px, _py] call earthworks_fnc_origHeight) - _pz > 1.2
    && {([_px, _py, [[_pos, ([_dir, _up] call earthworks_fnc_basis)#1, _up], _rooms] call earthworks_fnc_worldCorridors] call earthworks_fnc_corridorDist) < 0.4}
