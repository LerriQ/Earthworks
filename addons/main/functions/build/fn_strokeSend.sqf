/*
 * earthworks_fnc_strokeSend  (where the unit is local) - shovel, dirt and sound of somebody who digs, for players near by only
 * Params: [unit, just started?]
 */
params ["_unit"];
if (hasInterface) then { _this call earthworks_fnc_strokeFx };
if (!isMultiplayer) exitWith {};
private _who = allPlayers select { _x != player && {_x distance2D _unit < 220} };
if (_who isNotEqualTo []) then { ["earthworks_stroke", _this, _who] call CBA_fnc_targetEvent };
