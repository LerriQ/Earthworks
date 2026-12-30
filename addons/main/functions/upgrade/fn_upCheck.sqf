/*
 * earthworks_fnc_upCheck - may this upgrade be added there? Returns "" or the reason why not
 * Params: [definition, section, side (0 = net), side of the builder]
 */
params ["_def", "_host", "_side", "_who"];
if (isNull _host) exitWith { "Aim at a finished trench" };
if !((_host getVariable ["earthworks_side", sideUnknown]) in [_who, sideUnknown]) exitWith { "Not a trench of your side" };
private _why = ([_host, _def get "up", _side] call earthworks_fnc_upClass)#2;
if (_why != "") exitWith { _why };
if !(_host getVariable ["earthworks_built_srv", _host getVariable ["earthworks_built", false]]) exitWith { "Finish the trench first" };
if (([_host, _side] call earthworks_fnc_upHas) isNotEqualTo []) exitWith { ["It has sandbags on this side already", "It has a net already"] select (_side == 0) };
[_def, (_host getVariable "earthworks_pose")#0, _who] call earthworks_fnc_checkRules
