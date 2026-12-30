/*
 * earthworks_fnc_saveGuns  (server, once when the campaign runs) - the guns of our nests come back last
 * Antistasi Ultimate saves every gun near its bases on its own, ours as well. Two in the same place would throw each other
 * out of the nest, so its copy goes first.
 */
private _all = earthworks_saveLater; earthworks_saveLater = [];
private _twice = 0;
{
    _x params ["_root", "_i", "_at", "_fwd", "_up"];
    private _k = if (isNull _root) then { -1 } else { (_root getVariable ["earthworks_layout", []]) findIf { (_x#0) == _i } };
    if (!isNull _root) then { _root setVariable ["earthworks_saveWait", nil] };
    if (_k < 0 || {!(_root getVariable ["earthworks_built_srv", false])}) then { continue };
    private _entry = +((_root getVariable "earthworks_layout")#_k);
    {
        if (typeOf _x == (_entry#1) && {isNil { _x getVariable "earthworks_anchor" }} && {(getPosWorld _x) vectorDistance _at < 1.5} && {crew _x isEqualTo []}) then {
            private _gun = _x;
            { private _list = missionNamespace getVariable [_x, []]; if (_gun in _list) then { missionNamespace setVariable [_x, _list - [_gun], true] } } forEach ["staticsToSave", "staticsToFlip"];
            deleteVehicle _gun; _twice = _twice + 1;
        };
    } forEach ((ASLToAGL _at) nearEntities [["StaticWeapon"], 4]);
    { _entry set [_x + 2, [_at, _fwd, _up] select _x] } forEach [0, 1, 2];
    [_root, _entry] call earthworks_fnc_srvPart;
} forEach _all;
if (_all isNotEqualTo []) then { diag_log text format ["[Earthworks] Antistasi campaign: %1 guns are back, Antistasi had saved %2 of them as well", count _all, _twice] };
