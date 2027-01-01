/*
 * earthworks_fnc_partClass - resolves a part's class for a side. Params: [class or [west, east, guer], side]
 * Settings can put another class in its place (earthworks_swap, see earthworks_fnc_rulesRead)
 */
params ["_class", "_side"];
private _i = switch (_side) do { case west: { 0 }; case east: { 1 }; default { 2 } };
if (_class isEqualType []) then { _class = _class select (_i min (count _class - 1)) };
if (count earthworks_swap == 0) exitWith { _class };
private _new = earthworks_swap getOrDefault [toLower _class, []];
if (_new isEqualTo []) then { _class } else { _new#_i }
