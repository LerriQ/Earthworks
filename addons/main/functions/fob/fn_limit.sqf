/*
 * earthworks_fnc_limit - how many of this kind a FOB may have, and how many it has
 * Params: [definition, FOB radio]   Returns: [limit (0 = as many as you like), number there]
 * Things of the same kind (kin in buildables.hpp) count together: every position with a machine gun is a machine gun
 */
params ["_def", "_fob"];
private _limit = _def get "limit";
private _by = _def get "limitBy";
if (_by != "") then { _limit = round (missionNamespace getVariable [_by, _limit]) } else {
    if (_limit > 0 && {earthworks_set_limit != 1}) then { _limit = if (earthworks_set_limit <= 0) then { 0 } else { 1 max round (_limit * earthworks_set_limit) } };
};
private _kin = _def get "kin";
private _have = if (isNull _fob) then { 0 } else {
    { !isNull _x && {(_x getVariable ["earthworks_fob", objNull]) == _fob} && {((earthworks_defs getOrDefault [_x getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["kin", ""]) == _kin} } count earthworks_sites
};
[_limit, _have]
