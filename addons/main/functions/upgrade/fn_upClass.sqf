/*
 * earthworks_fnc_upClass - the model of an upgrade for a trench section
 * Params: [section, "net" or "par", side: 1 = right, -1 = left]   Returns: [class, heading to add, reason why not]
 */
params ["_host", "_kind", "_side"];
private _up = earthworks_ups getOrDefault [(earthworks_defs getOrDefault [_host getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["piece", ""], createHashMap];
if (count _up == 0) exitWith { ["", 0, "Does not fit this part of the trench"] };
if (_kind == "net") exitWith { [_up get "net", 0, ""] };
private _class = _up get (["left", "right"] select (_side > 0));
if (_class == "") exitWith { ["", 0, "The gun needs a free field of fire here"] };
[_class, [0, 180] select (_side < 0 && {(_up get "turn") > 0}), ""]
