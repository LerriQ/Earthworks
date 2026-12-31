/*
 * earthworks_fnc_zeusQuick  (where the Zeus is) - from the right click menu: no window, with the settings of the last time
 * Params: [position ASL, groups, heading (-1 = all round, -2 = towards the enemy), metres between two men (default: like the last time)]
 */
params ["_at", "_groups", "_dir", ["_space", -1]];
private _last = missionNamespace getVariable ["earthworks_zeusLast", [0, 5, false, 100, 1]];
if (_space < 0) then { _space = _last#1 };
([_at, _groups] call earthworks_fnc_zeusWho) params ["_from", "_men"];
if (_men isEqualTo []) exitWith { ["No AI infantry here"] call earthworks_fnc_zeusSay };
if (_dir == -2) then {
    _dir = [_from, _men] call earthworks_fnc_manFoe;
    if (_dir < 0) then { _dir = _last#0 };
};
private _plan = [_men, _from, _dir, _space, 250, _last param [4, 1]] call earthworks_fnc_manPlan;
if (_plan isEqualTo []) exitWith { ["No free place that looks this way in a trench within 250 m"] call earthworks_fnc_zeusSay };
[_plan, _last#2] call earthworks_fnc_manOrder;
earthworks_zeusLast = [if (_dir < 0) then { _dir } else { (45 * round (_dir / 45)) mod 360 }, _space, _last#2, _last#3, _last param [4, 1]];
[_plan, count _men] call earthworks_fnc_zeusDone;