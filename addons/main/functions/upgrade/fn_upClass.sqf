/*
 * earthworks_fnc_upClass - the model of an upgrade for a trench section
 * Params: [section, "net", "par" (sandbags), "bank" (earth) or "bridge", side: 1 = right, -1 = left]   Returns: [class, heading to add, reason why not]
 */
params ["_host", "_kind", "_side"];
private _up = earthworks_ups getOrDefault [(earthworks_defs getOrDefault [_host getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["piece", ""], createHashMap];
if (count _up == 0) exitWith { ["", 0, "Does not fit this part of the trench"] };
if (_kind == "net") exitWith { [_up get "net", 0, ""] };
if (_kind == "bridge") exitWith { [_up get "bridge", 0, ["", "Needs a straight section of 5 m or more"] select ((_up get "bridge") == "")] };
private _keys = [["left", "right"], ["bankL", "bankR"]] select (_kind == "bank");
private _class = _up get (_keys select (_side > 0));
if (_class == "") exitWith { ["", 0, ["Does not fit this part of the trench", "The gun needs a free field of fire here"] select ((_up get (_keys select (_side < 0))) != "")] };
// the left one is the right one turned round, where both walls are the same
[_class, [0, 180] select (_side < 0 && {_class == (_up get (_keys#1))}), ""]
