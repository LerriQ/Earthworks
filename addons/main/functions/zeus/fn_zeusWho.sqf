/*
 * earthworks_fnc_zeusWho - whom and which trench does a right click mean?
 * The selected or clicked groups, otherwise the enemy infantry around. The trench at the mouse, otherwise the one
 * next to the men. Params: [position ASL, groups]   Returns: [position to start from, soldiers]
 */
params ["_at", "_groups"];
_groups = (_groups arrayIntersect _groups) - [grpNull];
private _men = [];
if (_groups isNotEqualTo []) then { _men = [_at, 0, [], _groups] call earthworks_fnc_manFind };
if (_men isEqualTo []) then { _men = [_at, (missionNamespace getVariable ["earthworks_zeusLast", [0, 5, false, 100, 1]])#3, call earthworks_fnc_manSides] call earthworks_fnc_manFind };
if (_men isNotEqualTo [] && {([_at, 25] call earthworks_fnc_manSystems) isEqualTo []}) then {
    private _mid = [0, 0, 0]; { _mid = _mid vectorAdd getPosASL _x } forEach _men;
    _at = _mid vectorMultiply (1 / count _men);
};
[_at, _men]