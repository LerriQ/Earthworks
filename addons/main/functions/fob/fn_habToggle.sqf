/* earthworks_fnc_habToggle  (server) - switches the HAB respawn position on or off. Params: [root, on?] */
params ["_root", "_on"];
private _id = _root getVariable ["earthworks_respawn", []];
if (_on && {_id isEqualTo []}) then {
    (_root getVariable "earthworks_pose") params ["_pos", "_dir"];
    private _p = [_pos#0 - 5.5 * sin _dir, _pos#1 - 5.5 * cos _dir, 0];
    _root setVariable ["earthworks_respawn", [_root getVariable "earthworks_side", _p, "HAB"] call BIS_fnc_addRespawnPosition];
};
if (!_on && {_id isNotEqualTo []}) then {
    _id call BIS_fnc_removeRespawnPosition;
    _root setVariable ["earthworks_respawn", []];
};
_root setVariable ["earthworks_habActive", _on, true];
