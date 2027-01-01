/*
 * earthworks_fnc_nextVersion  (client) - the version that comes after this one (class Wheel in buildables.hpp)
 * Params: [definition id]   Returns: its number in the entry, -1 = there is no other one the player may build
 */
params ["_id"];
private _same = (earthworks_versions getOrDefault [_id, ["", []]])#1;
private _at = _same find _id; private _found = -1;
for "_i" from 1 to (count _same - 1) do {
    private _k = (_at + _i) mod count _same;
    if ([player, _same#_k] call earthworks_fnc_mayBuild) exitWith { _found = _k };
};
_found
