/*
 * earthworks_fnc_preSync  (server, or the editor) - finished trenches that nobody has to dig
 * Builds the sections of the list in one go. In the editor it is called again after every change and only
 * touches what is different. Must run unscheduled.
 * Params: [[definition id, x, y, heading, certain to fit?, object that is the model of the section or objNull], ...]
 *         in the order in which they are built. The certain ones come first, others only where there is room left
 * Fills earthworks_preHave: [object, what was asked for, site or objNull, reason why not, [origin ASL, heading, up]], same order
 */
params ["_list"];
if (isNil "earthworks_batch") then { earthworks_batch = [] };
([_list apply { _x select [0, 5] }] call earthworks_fnc_prePlan) params ["_nodes", "_secs"];
private _old = earthworks_preHave;
private _same = {       // nothing moved by more than a hair
    params ["_a", "_b"];
    _a isNotEqualTo [] && {count _a == count _b} && {(_a#0) == (_b#0)} && {
        private _ok = true;
        for "_i" from 1 to (count _a - 1) do { if (abs ((_a#_i) - (_b#_i)) > 0.03) exitWith { _ok = false } };
        _ok
    }
};
private _nr = -1;
earthworks_preHave = _list apply {
    _nr = _nr + 1;
    _x params ["_id", "", "", "", "", "_obj"];
    private _s = _secs#_nr;
    if (_s isEqualType "") then { continueWith [_obj, [], objNull, _s, []] };
    private _want = [_id, _s#0#0, _s#0#1, 1000 + sin (_s#1), 1000 + cos (_s#1)];
    { ((_nodes#(_x#1))#0) params ["_nx", "_ny"]; _want append [_nx, _ny] } forEach (_s#3);
    private _i = if (isNull _obj) then { -1 } else { _old findIf { (_x#0) isEqualTo _obj } };
    private _root = objNull;
    if (_i >= 0 && {[(_old#_i)#1, _want] call _same}) then { _root = (_old#_i)#2 };
    [_obj, _want, _root, "", _s select [0, 3]]
};
private _kept = earthworks_preHave apply { _x#2 };
{ if (!isNull (_x#2) && {!((_x#2) in _kept)}) then { [_x#2] call earthworks_fnc_srvRemove } } forEach _old;

private _objs = _nodes apply { objNull };
private _todo = [];
{ if (isNull (_x#2) && {(_x#1) isNotEqualTo []}) then { _todo pushBack [[1, 0] select ((_list#_forEachIndex)#4), -(count ((_secs#_forEachIndex)#3)), _forEachIndex] } } forEach earthworks_preHave;
_todo sort true;            // whole sections first, what hangs on them later
{
    private _have = earthworks_preHave#(_x#2);
    (_secs#(_x#2)) params ["_pos", "_dir", "_up", "_ends"];
    private _new = [];
    _ends = _ends apply {
        _x params ["_c", "_i", "_h"];
        (_nodes#_i) params ["_np", "_base", "_level"];
        private _node = _objs#_i;
        if (isNull _node) then {
            private _k = earthworks_nodes findIf { !isNull _x && {(_x getVariable "earthworks_node") params ["_at", "", "", ["_l", 0]]; _l == _level && {_at distance2D _np < 0.1}} };
            _node = if (_k >= 0) then { earthworks_nodes#_k } else { [_np, _base, sideUnknown, false, _level] call earthworks_fnc_nodeCreate };
            _objs set [_i, _node];
        };
        [_c, _np, _node, _h]
    };
    earthworks_why = "";
    private _root = [_have#1#0, _pos, _dir, _up, sideUnknown, _ends, false, false, _have#0] call earthworks_fnc_srvPlace;
    if (isNull _root) then { _have set [3, earthworks_why] } else {
        _have set [2, _root];
        [_root, 1] call earthworks_fnc_srvProgress;
    };
} forEach _todo;
// nodes of sections that could not be built
private _gone = earthworks_nodes select { !isNull _x && {([_x, "earthworks_arms", []] call earthworks_fnc_nodeGet) findIf { !isNull _x } < 0} };
{ _x setVariable ["earthworks_gone", true]; deleteVehicle _x } forEach _gone;
earthworks_nodes = earthworks_nodes select { !isNull _x && {!(_x in _gone)} };
call earthworks_fnc_batchEnd;