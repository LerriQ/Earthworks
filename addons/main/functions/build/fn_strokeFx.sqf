/*
 * earthworks_fnc_strokeFx  (every machine) - somebody digs near this player: keep his shovel, sound and dirt alive a little longer.
 * Params: [unit, just started?]   earthworks_fnc_digTick shows it all in step with the animation
 */
params ["_unit", ["_first", false]];
if (!hasInterface || {isNull _unit} || {_unit distance positionCameraToWorld [0, 0, 0] > 150}) exitWith {};
private _until = diag_tickTime + ([2.5, 10] select _first);
private _i = earthworks_shovels findIf { (_x#0) isEqualTo _unit };
if (_i >= 0) then {
    (earthworks_shovels select _i) set [2, _until];
} else {
    earthworks_shovels pushBack [_unit, objNull, _until, -1, 0];
};
