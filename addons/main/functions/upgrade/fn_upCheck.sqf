/*
 * earthworks_fnc_upCheck - may this upgrade be added there? Returns "" or the reason why not
 * Params: [definition, section, side (0 = net, 2 = bridge, 1 and -1 = edges), side of the builder]
 */
params ["_def", "_host", "_side", "_who"];
if (isNull _host) exitWith { "Aim at a finished trench" };
if !((_host getVariable ["earthworks_side", sideUnknown]) in [_who, sideUnknown]) exitWith { "Not a trench of your side" };
private _why = ([_host, _def get "up", _side] call earthworks_fnc_upClass)#2;
if (_why != "") exitWith { _why };
if !(_host getVariable ["earthworks_built_srv", _host getVariable ["earthworks_built", false]]) exitWith { "Finish the trench first" };
private _there = ([_host] call earthworks_fnc_upHas) apply { [(_x getVariable "earthworks_on")#1, (earthworks_defs getOrDefault [_x getVariable "earthworks_def", createHashMap]) getOrDefault ["name", ""]] };
if (_there findIf { _x#0 == _side } >= 0) exitWith { switch (_side) do { case 0: { "It has a net already" }; case 2: { "It has a bridge already" }; default { "There is something on this side already" } } };
// a bridge needs all of it
if (_side == 2 && {_there isNotEqualTo []}) exitWith { format ["Take down first: %1", _there#0#1] };
if (_there findIf { _x#0 == 2 } >= 0) exitWith { "There is a bridge over it" };
[_def, (_host getVariable "earthworks_pose")#0, _who] call earthworks_fnc_checkRules
