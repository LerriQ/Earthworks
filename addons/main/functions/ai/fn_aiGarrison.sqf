/*
 * earthworks_fnc_aiGarrison  (where the unit is local, once a second for soldiers near dug ground)
 * Garrison tools of other mods (LAMBS, Zeus Enhanced) find the places of earthworks_fnc_pieceProps, but not the way there, and
 * whoever did arrive followed his leader out again. A soldier such a tool sent to one of our places, or put there, gets it as his
 * post (earthworks_fnc_aiPost). He gives it up when the same tool lets him go, or his group is sent somewhere else.
 * Params: [unit]
 */
params ["_unit"];
private _by = if (_unit getVariable ["zen_ai_garrisoned", false]) then { 1 } else { [0, 2] select ((group _unit getVariable ["lambs_main_currentTactic", ""]) isEqualTo "taskGarrison") };
private _had = _unit getVariable ["earthworks_garrison", 0];
if (_by == 0 && {_had == 0}) exitWith {};
if (!isNil { _unit getVariable "earthworks_post" }) exitWith {
    // (LAMBS takes back the switch that earthworks_fnc_aiPost has set)
    if (_had == 1 && {_by != 1} || {_had == 2 && {isNil { _unit getVariable "lambs_danger_disableAI" }}}) then { [_unit, false] call earthworks_fnc_aiPost };
};
if (_by == 0 || {captive _unit} || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith {};
(expectedDestination _unit) params ["_dest", "_mode"];
private _p = getPosASL _unit;
private _walks = _mode == "LEADER PLANNED" && {!unitReady _unit} && {_dest distance2D _p > 1.3};
if (!_walks) then { _dest = _p };
private _c = earthworks_cellSize;
private _ours = {       // one of our places, not a house of somebody else
    (getPosASL _this) params ["_px", "_py", "_pz"];
    [floor (_px / _c), floor (_py / _c)] in earthworks_cells && {([_px, _py] call earthworks_fnc_origHeight) - _pz > 0.6}
};
private _near = nearestObjects [[_dest#0, _dest#1, 0], ["CBA_BuildingPos"], 1.5, true];
private _i = _near findIf { _x call _ours };
if (_i < 0 && {_by == 2} && {!_walks} && {_unit checkAIFeature "PATH"} && {time > (_unit getVariable ["earthworks_garrisonNext", 0])}) then {
    // LAMBS had no place for him, or the engine gave up on the way there: the nearest free one in that area
    _unit setVariable ["earthworks_garrisonNext", time + 4 + random 2];
    private _g = group _unit; private _k = currentWaypoint _g;
    if (_k >= count waypoints _g || {waypointType [_g, _k] != "HOLD"}) exitWith {};
    private _taken = (allUnits - [_unit]) select { isNull objectParent _x && {_x distance2D _unit < 300} } apply { (_x getVariable ["earthworks_post", [getPosASL _x]])#0 };
    _near = (nearestObjects [waypointPosition [_g, _k], ["CBA_BuildingPos"], 15 max waypointCompletionRadius [_g, _k], true]) select {
        private _q = getPosASL _x;
        _x call _ours && {_taken findIf { _x distance _q < 1 } < 0}
    };
    if (_near isEqualTo []) exitWith {};
    _near = _near apply { [_x distance2D _unit, _x] }; _near sort true; _near = [_near#0#1];
    _i = 0;
};
if (_i < 0) exitWith {};
private _pos = getPosASL (_near#_i); private _dir = getDir (_near#_i);
// sandbags on that edge: at the slot beside it
private _slot = (call earthworks_fnc_aiPlaces) findIf { (_x param [3, false]) && {(_x#0) distance _pos < 1.3} && {cos ((_x#1) - _dir) > 0.7} };
if (_slot >= 0) then { _pos = earthworks_aiSpots#_slot#0; _dir = earthworks_aiSpots#_slot#1 };
_unit setVariable ["earthworks_garrison", _by, true];
[_unit, _pos, _dir, _p distance _pos < 1.4, true] call earthworks_fnc_manPost;
