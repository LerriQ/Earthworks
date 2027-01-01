/*
 * earthworks_fnc_preStart  (server, once, before anything moves)
 * Turns what the mission maker placed in the editor into real trenches. Soldiers and things still are exactly
 * where he put them, below the ground: when the first frame is simulated, the trench is there.
 */
private _ents = allMissionObjects "earthworks_eden_base";
private _tpls = allMissionObjects "earthworks_eden_tpl";
if (_ents isEqualTo [] && {_tpls isEqualTo []}) exitWith {};
private _t = diag_tickTime;
// the numbers from the editor, see earthworks_fnc_edenSync: -1 did not fit there either, -2 was never looked at (a script made it)
private _skip = 0; private _order = [];
{
    private _ent = _x;
    private _no = _x getVariable ["earthworks_order", -2];
    if (_no == -1) then { _skip = _skip + 1 } else {
        (getPosWorld _x) params ["_px", "_py"];
        _order pushBack [[_no, 1e6] select (_no < 0), _forEachIndex, [getText (configOf _x >> "earthworks_def"), _px, _py, getDir _x, _no >= 0, objNull], _x getVariable ["earthworks_deploySide", "NONE"],
            ["upNet", "upR", "upL", "upBR", "upBL", "upBridge"] apply { _ent getVariable ["earthworks_" + _x, false] }];
    };
} forEach _ents;
_order sort true;
private _list = _order apply { _x#2 };
private _ups = _order apply { _x#4 };             // nets and sandbags
private _deploy = _order apply { _x#3 };        // may players travel there?
{ deleteVehicle _x } forEach _ents;
[_list] call earthworks_fnc_preSync;
{ private _site = (earthworks_preHave#_forEachIndex)#2; if (_x != "NONE" && {!isNull _site}) then { _site setVariable ["earthworks_deploySide", _x, true] } } forEach _deploy;
if (_deploy findIf { _x != "NONE" } >= 0) then { call earthworks_fnc_deployState };
{
    private _site = (earthworks_preHave#_forEachIndex)#2; private _want = _x;
    if (isNull _site) then { continue };
    {
        if (_want#_forEachIndex) then {
            private _up = [_x#0, _site, _x#1, sideUnknown] call earthworks_fnc_srvUp;
            if (!isNull _up) then { [_up, 1] call earthworks_fnc_srvProgress };
        };
    } forEach [["UpNet", 0], ["UpParapet", 1], ["UpParapet", -1], ["UpBank", 1], ["UpBank", -1], ["UpBridge", 2]];
} forEach _ups;
publicVariable "earthworks_nodes";
publicVariable "earthworks_sites";
{ if ((_x#3) != "") then { diag_log text format ["[Earthworks] editor: %1 at %2 was not built: %3", (_list#_forEachIndex)#0, mapGridPosition [(_list#_forEachIndex)#1, (_list#_forEachIndex)#2, 0], _x#3] } } forEach earthworks_preHave;
private _built = { !isNull (_x#2) } count earthworks_preHave;
earthworks_preLeft = []; { if (isNull (_x#2)) then { (_list#_forEachIndex) params ["", "_px", "_py"]; earthworks_preLeft pushBack [_px, _py] } } forEach earthworks_preHave;       // for earthworks_fnc_preVehicles
earthworks_preHave = [];
// layouts that never were unpacked in the editor (undone there, or placed by a script)
{
    private _id = getText (configOf _x >> "earthworks_tpl"); private _side = [west, east, independent] select getNumber (configOf _x >> "earthworks_tplSide");
    private _def = earthworks_defs get _id;
    private _p = getPosWorld _x; private _dir = getDir _x;
    deleteVehicle _x;
    if (isNil "_def" || {(_def get "type") in ["trench", "upgrade"]}) then { continue };
    _p set [2, _p call earthworks_fnc_origHeight];
    private _root = [_id, _p, _dir, if ((_def get "align") == 0) then { [0, 0, 1] } else { [_p#0, _p#1, 2] call earthworks_fnc_groundNormal }, _side, [], false] call earthworks_fnc_srvPlace;
    if (!isNull _root) then { [_root, 1] call earthworks_fnc_srvProgress };
} forEach _tpls;
call earthworks_fnc_preUnits;
_skip = _skip + count _list - _built;
diag_log text format ["[Earthworks] editor: %1 trench sections built in %2 s, %3 left out", _built, (diag_tickTime - _t) toFixed 2, _skip];
if (_skip > 0 && {is3DENPreview}) then { systemChat format ["Earthworks: %1 trench sections do not fit and were left out. They have a sign in the editor.", _skip] };