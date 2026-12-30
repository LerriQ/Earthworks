/*
 * earthworks_fnc_edenSync  (editor) - digs, moves and fills in what changed, joins what was just placed
 * Snapping and unpacking are steps of their own in the history, right after what the mission maker did. When he
 * undoes or repeats one of them, the other one follows, so that it feels like a single step.
 */
private _step = earthworks_edenUndo; earthworks_edenUndo = false;
private _asIs = _step isEqualType "";
private _all = all3DENEntities#0;
private _tpls = _all select { _x isKindOf "earthworks_eden_tpl" };
if (_asIs && {_step != ""} && {_tpls isNotEqualTo [] || {_all findIf {
    // it is where he put it once, before it was snapped (heights differ, they depend on what is dug)
    private _here = getPosWorld _x; private _fwd = vectorDir _x;
    private _last = _x getVariable ["earthworks_edenLast", []];
    (_x getVariable ["earthworks_edenPre", []]) findIf { _here distance2D (_x#0) < 0.004 && {_fwd distance2D (_x#1) < 0.05} } >= 0
        && {(getPosWorld _x) vectorDistance (_last#0) > 0.004 || {(vectorDir _x) vectorDistance (_last#1) > 0.002} || {(vectorUp _x) vectorDistance (_last#2) > 0.002}}
} >= 0}}) then {
    do3DENAction _step;
    earthworks_edenUndo = false;
    _all = all3DENEntities#0;
    _tpls = [];
};
earthworks_edenKeep = false;
if (!_asIs) then { { [_x] call earthworks_fnc_edenUnpack; _all = all3DENEntities#0 } forEach _tpls };
_all = _all select { _x isKindOf "earthworks_eden_base" };
if (_all isEqualTo [] && {earthworks_preHave isEqualTo []}) exitWith {};

private _changed = _all select {
    private _was = _x getVariable ["earthworks_edenAt", []];
    // (lifted or tilted by hand as well: it goes back onto the ground)
    private _last = _x getVariable ["earthworks_edenLast", [getPosWorld _x, 0, vectorUp _x]];
    _was isEqualTo [] || {_was distance2D getPosWorld _x > 0.03} || {abs (((getDir _x - (_was#2) + 1260) mod 360) - 180) > 0.3}
        || {abs ((getPosWorld _x)#2 - (_last#0#2)) > 0.02} || {(vectorUp _x) vectorDistance (_last#2) > 0.01}
};
// something else was changed: nothing to do
if (_changed isEqualTo [] && {count _all == count earthworks_preHave} && {earthworks_preHave findIf { isNull (_x#2) || {!((_x#0) in _all)} } < 0}) exitWith {};
// (just moved: it may join the others, but must not move them)
private _loose = _changed select { !_asIs || {(_x getVariable ["earthworks_edenAt", []]) isNotEqualTo []} };
{ _x setVariable ["earthworks_edenRaw", [getPosWorld _x, vectorDir _x, vectorUp _x]] } forEach _changed;
earthworks_batch = [];
{
    if (!isNull (_x#2) && {!((_x#0) in _all) || {(_x#0) in _changed}}) then { [_x#2] call earthworks_fnc_srvRemove; _x set [2, objNull] };
} forEach earthworks_preHave;

private _at = { (getPosWorld _this) params ["_px", "_py"]; [_px, _py, getDir _this] };
if (!_asIs && {count _changed == 1} && {!earthworks_edenKeep}) then {
    private _ent = _changed#0;
    private _s = [_ent, _ent getVariable ["earthworks_edenAt", []]] call earthworks_fnc_edenSnap;
    _ent setVariable ["earthworks_edenAt", if (_s isEqualTo []) then { _ent call _at } else { _s select [0, 3] }];
} else {
    { _x setVariable ["earthworks_edenAt", _x call _at] } forEach _changed;
    // several at once (pasted, moved together) stay as they are to each other. If one of their ends comes close to
    // a node in a direction that fits, all of them are moved there
    if (!_asIs && {_changed isNotEqualTo []} && {!earthworks_edenKeep}) then {
        ([_changed apply { [getText (configOf _x >> "earthworks_def")] + (_x getVariable "earthworks_edenAt") + [true] }] call earthworks_fnc_prePlan) params ["_ns", "_secs"];
        private _best = 2; private _move = [];
        {
            if (_x isEqualType []) then { {
                _x params ["", "_i", "_h"];
                (_ns#_i) params ["_p", "", "_level"];
                {
                    _x params ["_d", "_node"];
                    if (_d < _best && {([_node, _h] call earthworks_fnc_nodeDir) in ([_node] call earthworks_fnc_nodeFree)}) then {
                        _best = _d; _move = ((_node getVariable "earthworks_node")#0) vectorDiff _p;
                    };
                } forEach ([_p, 2, sideUnknown, [_level]] call earthworks_fnc_nodesNear);
            } forEach (_x#3) };
        } forEach _secs;
        if (_move isNotEqualTo []) then { {
            private _a = _x getVariable "earthworks_edenAt";
            _x setVariable ["earthworks_edenAt", [(_a#0) + (_move#0), (_a#1) + (_move#1), _a#2]];
        } forEach _changed };
    };
};

// Every section that was built has a number, which is saved with the scenario: opened again and at mission start they are
// built in the same order, so that nothing that does not fit (-1) can take the place of something that did
private _order = [];
{
    private _no = _x getVariable "earthworks_edenNo";
    if (isNil "_no") then { _no = if (_asIs) then { ((_x get3DENAttribute "earthworks_order") param [0, -2]) } else { -2 }; _x setVariable ["earthworks_edenNo", _no] };
    private _sure = _no >= 0 && {!(_x in _loose)};
    _order pushBack [if (_sure) then { _no } else { 1e6 + abs _no }, _forEachIndex, _sure];
} forEach _all;
_order sort true;
[_order apply { private _e = _all#(_x#1); [getText (configOf _e >> "earthworks_def")] + (_e getVariable "earthworks_edenAt") + [_x#2, _e] }] call earthworks_fnc_preSync;
private _next = 1 + selectMax ([-1] + (_all apply { _x getVariable "earthworks_edenNo" }));
earthworks_edenJob = [];
{
    _x params ["_ent", "", "_root"];
    private _no = _ent getVariable "earthworks_edenNo";
    private _want = if (isNull _root) then { -1 } else { if (_no >= 0) then { _no } else { _next = _next + 1; _next - 1 } };
    if (_want != _no) then { _ent setVariable ["earthworks_edenNo", _want]; earthworks_edenJob pushBack [_ent, _want] };
} forEach earthworks_preHave;
if (earthworks_edenJob isNotEqualTo []) then { ignore3DENHistory { { (_x#0) set3DENAttribute ["earthworks_order", _x#1] } forEach earthworks_edenJob } };

// the objects follow
earthworks_edenJob = [];
{
    _x params ["_ent", "", "_root", "_why", "_pose"];
    _ent setVariable ["earthworks_why", _why];
    if (_why != "") then { { _ent setObjectTexture [_x, "#(argb,8,8,3)color(0.45,0.12,0.07,1.0,CO)"] } forEach [0, 1] };
    if (_why != "") then {      // it stays where it was dropped
        (_ent getVariable "earthworks_edenAt") params ["_px", "_py", "_dir"];
        _pose = [[_px, _py, [_px, _py] call earthworks_fnc_origHeight], _dir, [_px, _py, 2] call earthworks_fnc_groundNormal];
    };
    // (a built section has its pose already, what the editor knows about it may be older)
    private _pre = [getPosWorld _ent, vectorDir _ent, vectorUp _ent];
    if (_ent in _changed) then { _pre = _ent getVariable "earthworks_edenRaw" };
    private _up = _pose#2; private _fwd = ([_pose#1, _up] call earthworks_fnc_basis)#1;
    if ((_pre#0) vectorDistance (_pose#0) > 0.004 || {(_pre#1) vectorDistance _fwd > 0.002} || {(_pre#2) vectorDistance _up > 0.002}) then {
        _ent setPosWorld (_pre#0); _ent setVectorDirAndUp [_pre#1, _pre#2];
        if (!_asIs) then {
            private _raw = _ent getVariable ["earthworks_edenPre", []];
            _ent setVariable ["earthworks_edenPre", (_raw + [_pre]) select [0 max (count _raw - 40), 41]];
        };
        earthworks_edenJob pushBack ([_ent] + _pose);
    };
} forEach earthworks_preHave;
if (earthworks_edenJob isNotEqualTo []) then {
    private _write = { { _x call earthworks_fnc_edenSet } forEach earthworks_edenJob };
    if (_asIs) then { ignore3DENHistory _write } else { collect3DENHistory _write };
};
{ _x setVariable ["earthworks_edenAt", _x call _at]; _x setVariable ["earthworks_edenLast", [getPosWorld _x, vectorDir _x, vectorUp _x]] } forEach _all;