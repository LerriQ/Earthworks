/*
 * earthworks_fnc_canUseWheel - may this unit open the build wheel?
 * Missions can decide it for one unit: _unit setVariable ["earthworks_canBuild", true, true]
 */
params ["_unit"];
if (!alive _unit || {vehicle _unit != _unit} || {lifeState _unit == "INCAPACITATED"}) exitWith { false };
[_unit] call earthworks_fnc_canBuild