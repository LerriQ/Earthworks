/*
 * earthworks_fnc_supplyTarget  (client)
 * What the supply action would do right now. Returns [] or [mode, truck, place, title]
 */
params ["_unit"];
if (earthworks_set_simple || earthworks_set_infinite) exitWith { [] };
private _truck = vehicle _unit;
if (_truck == _unit) then { _truck = cursorObject; if (_truck distance _unit > 9) then { _truck = objNull } } else { if (driver _truck != _unit) then { _truck = objNull } };
if !([_truck] call earthworks_fnc_isTruck) exitWith { [] };
if (abs speed _truck > 5) exitWith { [] };
private _load = _truck getVariable ["earthworks_truck", earthworks_set_truck];
private _depot = (nearestObjects [_truck, [], 30]) findIf { _x isKindOf "earthworks_supply_depot" || {_x getVariable ["earthworks_depot", false]} };
if (_depot >= 0 && {_load < earthworks_set_truck}) exitWith { ["load", _truck, objNull, format ["Load supplies (%1 / %2)", round _load, round earthworks_set_truck]] };
private _fob = [getPosWorld _truck, side group _unit] call earthworks_fnc_nearFob;
if (isNull _fob || {_fob distance2D _truck > 40} || {_load <= 0}) exitWith { [] };
["unload", _truck, _fob, format ["Unload %1 supplies (%2 left)", round (_load min 500), round _load]]
