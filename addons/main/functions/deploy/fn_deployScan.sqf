/*
 * earthworks_fnc_deployScan  (client, from earthworks_fnc_scan) - can the player travel from where he is?
 * earthworks_deployAct: [] or [Deployment Point or hideout he starts from, where he can go, text of the action]
 * Params: [unit, side, object he looks at]
 */
params ["_unit", "_side", "_aim"];
earthworks_deployAct = [];
if (!earthworks_set_deploy || {earthworks_signs isEqualTo []}) exitWith {};
private _signs = ([_side] call earthworks_fnc_deploySigns) select { _x distance _unit < 5 };
// the board itself, or he stands in front of it and looks roughly that way (over it, or between its legs)
private _i = if (_aim in _signs) then { _signs find _aim } else {
    _signs findIf { _x distance _unit < 3.5 && {abs (((_unit getDir _x) - getDirVisual _unit + 540) mod 360 - 180) < 35} }
};
if (_i >= 0) exitWith { earthworks_deployAct = [_signs#_i] call earthworks_fnc_deployFrom };
private _sites = [_side] call earthworks_fnc_deploySites;
_i = _sites findIf { [_unit, _x] call earthworks_fnc_deployIn };
if (_i >= 0) then {
    earthworks_deployAct = [_sites#_i] call earthworks_fnc_deployFrom;
    if ((earthworks_deployAct#1) isEqualTo []) then { earthworks_deployAct = [] };
};
