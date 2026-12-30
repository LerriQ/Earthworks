/*
 * earthworks_fnc_fitLength
 * The plain section whose length comes closest to a distance between two nodes.
 * Params: [metres, earthworks_lengths or earthworks_tunnelLengths]   Returns: [metres, definition id, piece], [] = no section is that short or that long
 */
params ["_d", ["_list", earthworks_lengths]];
if (_d < (_list#0#0) - 0.13 || {_d > (_list select -1)#0 + 0.13}) exitWith { [] };
private _off = _list apply { abs ((_x#0) - _d) };
_list select (_off find selectMin _off)
