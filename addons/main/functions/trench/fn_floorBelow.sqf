/*
 * earthworks_fnc_floorBelow - height (ASL) of the first floor below a point, or [] if there is none
 * The flat discs that lie over trenches at ground level (earthworks_fnc_clearGround) count as walkable for this
 * command, but nobody stands on them.
 * Params: [position ASL, metres down, unit to ignore]
 */
params ["_from", "_down", ["_unit", objNull]];
private _hits = lineIntersectsSurfaces [_from, _from vectorAdd [0, 0, -_down], _unit, objNull, true, 5, "ROADWAY", "NONE"];
private _i = _hits findIf { !("ClutterCutter" in typeOf (_x#2)) };
if (_i < 0) then { [] } else { [(_hits#_i)#0#2] }
