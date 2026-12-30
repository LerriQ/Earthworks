/*
 * earthworks_fnc_linkCheck - can all sections of a connection be dug? Returns "" or the reason why not
 * Params: [sections, see earthworks_fnc_linkRoute, ignored objects]
 */
params ["_list", ["_ignore", []]];
if (_list isEqualTo []) exitWith { "No section has that length" };
private _joins = [];
{ { if (!isNull (_x#2)) then { _joins pushBackUnique (_x#2) } } forEach (_x#3) } forEach _list;
private _reason = "";
{
    _x params ["_pos", "_dir", "_up", "_ends", "_id"];
    private _def = earthworks_defs get _id;
    _reason = [_def get "piece", _pos, _dir, _up, _ends, _def get "maxSlope", _ignore, _joins] call earthworks_fnc_trenchCheck;
    if (_reason != "") exitWith {};
} forEach _list;
if (_reason != "") exitWith { _reason };
for "_i" from 1 to (count _list - 1) do {
    if ((((_list#_i)#2) vectorDotProduct ((_list#(_i - 1))#2)) < 0.974 && {(earthworks_pieces get ((earthworks_defs get ((_list#_i)#4)) get "piece")) get "tunnel"}) exitWith { _reason = "The ground bends too much for a tunnel" };
};
if (_reason != "") exitWith { _reason };
// the sections among each other. (Neighbours share a node, there they are 90 degrees apart)
private _feet = _list apply { [(earthworks_defs get (_x#4)) get "piece", _x#0, _x#1, _x#2] call earthworks_fnc_trenchFoot };
for "_i" from 0 to (count _feet - 3) do {
    for "_j" from (_i + 2) to (count _feet - 1) do {
        if ([_feet#_j, _feet#_i] call earthworks_fnc_footGap) exitWith { _reason = "The way would cross itself" };
    };
    if (_reason != "") exitWith {};
};
_reason
