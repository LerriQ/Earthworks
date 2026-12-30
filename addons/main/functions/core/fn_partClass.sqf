/* earthworks_fnc_partClass - resolves a part's class for a side. Params: [class or [west, east, guer], side] */
params ["_class", "_side"];
if (_class isEqualType "") exitWith { _class };
_class select ((switch (_side) do { case west: { 0 }; case east: { 1 }; default { 2 } }) min (count _class - 1))
