/*
 * earthworks_fnc_aiWatch  (where the unit is local) - at rest he looks over the edge of the trench, not at his leader's back
 * Params: [unit, heading (-1 = wherever he likes)]
 */
params ["_unit", "_dir"];
if ((_unit getVariable ["earthworks_aiWatch", -1]) isEqualTo _dir) exitWith {};
_unit setVariable ["earthworks_aiWatch", _dir];
_unit doWatch (if (_dir < 0) then { objNull } else { ASLToAGL ((getPosASL _unit) vectorAdd [60 * sin _dir, 60 * cos _dir, 1]) });
