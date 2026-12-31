/*
 * earthworks_fnc_zeusOpen  (where the Zeus is) - the window of the module "Man the Trenches"
 * Params: [position ASL, groups it is meant for ([] = the infantry around the position)]
 */
params ["_at", ["_groups", []]];
_groups = (_groups arrayIntersect _groups) - [grpNull];
if (([_at, 250] call earthworks_fnc_manSystems) isEqualTo []) exitWith { ["There is no finished trench within 250 m"] call earthworks_fnc_zeusSay };
if (_groups isNotEqualTo [] && {([_at, 0, [], _groups] call earthworks_fnc_manFind) isEqualTo []}) exitWith { ["Only AI soldiers on foot can man a trench"] call earthworks_fnc_zeusSay };
// the choices of the last time come first
private _last = missionNamespace getVariable ["earthworks_zeusLast", [0, 5, false, 100, 1]];
earthworks_zm = createHashMapFromArray [
    ["at", _at], ["groups", _groups], ["around", _groups isEqualTo []], ["dir", _last#0], ["space", _last#1], ["quick", _last#2], ["radius", _last#3], ["under", _last param [4, 1]],
    ["sides", call earthworks_fnc_manSides], ["plan", []], ["men", []], ["dirty", true], ["next", 0]
];
// they most likely shall look towards the enemy
private _foe = [_at, [_at, _last#3, call earthworks_fnc_manSides, _groups] call earthworks_fnc_manFind] call earthworks_fnc_manFoe;
if (_foe >= 0) then { earthworks_zm set ["dir", (45 * round (_foe / 45)) mod 360] };
createDialog "earthworks_zeusMan"