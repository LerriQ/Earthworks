/*
 * earthworks_fnc_saveUnpack  (server, unscheduled) - builds everything again. Params: [data of earthworks_fnc_savePack]
 */
params ["_data"];
if (count _data < 3 || {(_data#0) isNotEqualTo 1}) exitWith {};
earthworks_saveBack = true;
_data params ["", "_nodes", "_sites", ["_radios", []]];
private _t = diag_tickTime;
private _num = { _this apply { if (_x isEqualType "") then { parseNumber _x } else { _x } } };
private _side = { [sideUnknown, west, east, independent, civilian] select (1 + (["WEST", "EAST", "GUER", "CIV"] find _this)) };
_nodes = _nodes apply { [(_x#0) call _num, ([_x#1] call _num)#0, (_x#2) call _side, _x#3] };
private _hadNodes = +earthworks_nodes; private _hadSites = +earthworks_sites;       // (from the mission itself)
private _made = []; private _bad = [];
earthworks_batch = [];
// the points where sections meet
private _used = []; { { _used pushBackUnique (_x#1) } forEach (_x#4) } forEach _sites;
private _objs = _nodes apply {
    _x params ["_np", "_base", "_ns", "_level"];
    if !(_forEachIndex in _used) then { continueWith objNull };
    private _k = _hadNodes findIf { !isNull _x && {(_x getVariable "earthworks_node") params ["_there", "", "", ["_l", 0]]; _l == _level && {_there distance2D _np < 0.1}} };
    if (_k >= 0) then { _hadNodes#_k } else { [_np, _base, _ns, false, _level] call earthworks_fnc_nodeCreate }
};
earthworks_saveBusy = true;         // all of this has fitted before, see earthworks_fnc_srvPlace
{
    _x params ["_id", "_pose", "_who", "_p", "_links", "_on", "_gone", "_guns", "_supply", "_paid", "", "_goSide", "_goName"];
    _who = _who call _side;
    _pose params ["_at", "_dir", "_up"];
    _at = _at call _num; _dir = ([_dir] call _num)#0;
    private _root = objNull;
    if (isNil { earthworks_defs get _id }) then { _bad pushBack _id; _made pushBack objNull; continue };
    if (_on isNotEqualTo []) then {
        private _host = if ((_on#0) < 0) then { objNull } else { _made param [_on#0, objNull] };
        if (!isNull _host) then { _root = ([_host, _on#1] call earthworks_fnc_upHas) param [0, objNull] };
        if (isNull _root) then { _root = [_id, _host, _on#1, _who] call earthworks_fnc_srvUp };
    } else {
        private _i = _hadSites findIf { !isNull _x && {(_x getVariable ["earthworks_def", ""]) == _id} && {((_x getVariable "earthworks_pose")#0) vectorDistance _at < 0.3} };
        if (_i >= 0) exitWith { _root = _hadSites#_i };
        private _ends = _links apply {
            _x params ["_end", "_n", "_arm"];
            (_nodes#_n) params ["_np", "_base"];
            [_end, _np, _objs#_n, (_base + 30 * _arm) mod 360]
        };
        _root = [_id, _at, _dir, _up, _who, _ends, false, false] call earthworks_fnc_srvPlace;
    };
    _made pushBack _root;
    if (isNull _root) then { _bad pushBack _id; continue };
    _root setVariable ["earthworks_paid", _paid];
    if (_supply >= 0) then { _root setVariable ["earthworks_supply", _supply, true] };
    if (_goSide != "") then { _root setVariable ["earthworks_deploySide", _goSide, true] };
    if (_goName != "") then { _root setVariable ["earthworks_deployName", _goName, true] };
    [_root, _p] call earthworks_fnc_srvProgress;
    private _parts = _root getVariable ["earthworks_parts", []];
    { private _o = _parts param [_x, objNull]; if (!isNull _o) then { deleteVehicle _o } } forEach _gone;
    // guns wait until Antistasi has put back its own ones
    {
        _x params ["_i", "_gp", "_gd", "_gu"];
        private _o = _parts param [_i, objNull];
        if (!isNull _o) then { deleteVehicle _o; _root setVariable ["earthworks_saveWait", true]; earthworks_saveLater pushBack [_root, _i, _gp call _num, _gd, _gu] };
    } forEach _guns;
} forEach _sites;
earthworks_saveBusy = nil;
call earthworks_fnc_batchEnd;
// which radio they belong to: the refund goes there
{
    private _fob = if ((_x#10) < 0) then { objNull } else { _made param [_x#10, objNull] };
    private _root = _made#_forEachIndex;
    if (!isNull _root && {(_root getVariable ["earthworks_fob", objNull]) isNotEqualTo _fob}) then { _root setVariable ["earthworks_fob", _fob, true] };
} forEach _sites;
earthworks_oldFobs = _radios apply { [(_x#0) call _num, (_x#1) call _side, _x#2] };
["earthworks_nodes", earthworks_nodes - _hadNodes] call earthworks_fnc_listSend;
["earthworks_sites", earthworks_sites - _hadSites] call earthworks_fnc_listSend;
diag_log text format ["[Earthworks] Antistasi campaign: %1 of %2 buildings are back after %3 s%4", { !isNull _x } count _made, count _sites, (diag_tickTime - _t) toFixed 2, if (_bad isEqualTo []) then { "" } else { format [", not possible: %1", _bad] }];
