/*
 * earthworks_fnc_edenUp  (editor, after earthworks_fnc_edenSync) - nets and sandbags are attributes of a section: shows what is ticked
 */
{
    _x params ["_ent", "", "_root"];
    if (isNull _root || {isNull _ent} || {!(((earthworks_defs get (_root getVariable "earthworks_def")) get "piece") in earthworks_ups)}) then { continue };
    {
        _x params ["_name", "_id", "_side"];
        private _want = (_ent get3DENAttribute _name) param [0, false];
        private _have = ([_root, _side] call earthworks_fnc_upHas) select { (_x getVariable "earthworks_def") == _id };
        if (_want && {_have isEqualTo []}) then {
            private _up = [_id, _root, _side, sideUnknown] call earthworks_fnc_srvUp;
            if (!isNull _up) then { [_up, 1] call earthworks_fnc_srvProgress };
        };
        if (!_want) then { { [_x] call earthworks_fnc_srvRemove } forEach _have };
    } forEach [["earthworks_upNet", "UpNet", 0], ["earthworks_upR", "UpParapet", 1], ["earthworks_upL", "UpParapet", -1],
        ["earthworks_upBR", "UpBank", 1], ["earthworks_upBL", "UpBank", -1], ["earthworks_upBridge", "UpBridge", 2]];
} forEach earthworks_preHave;
