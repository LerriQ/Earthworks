/*
 * earthworks_fnc_canUseWheel - may this unit open the build wheel?
 * Missions can decide it for one unit: _unit setVariable ["earthworks_canBuild", true, true]
 */
params ["_unit"];
if (!alive _unit || {vehicle _unit != _unit} || {lifeState _unit == "INCAPACITATED"}) exitWith { false };
if (!earthworks_whoSet) exitWith { [_unit] call earthworks_fnc_canBuild };
// some segments of the wheel have a rule of their own: is there anything left for this one?
earthworks_cats findIf { private _first = (_x#4) findIf { !(_x in earthworks_leftOut) }; _first >= 0 && {[_unit, (_x#4)#_first] call earthworks_fnc_mayBuild} } >= 0
