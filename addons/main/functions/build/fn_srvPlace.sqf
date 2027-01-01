/*
 * earthworks_fnc_srvPlace  (server) - turns a placement request into a blueprint
 * Params: [definition id, position ASL, heading, up, unit, ends of a trench section, check the distance?,
 *         tell everybody the new lists?, object that is the model of the section already (editor),
 *         nodes that are joined at the same time, see earthworks_fnc_trenchCheck]
 *         A side in place of the unit: built by the mission, free of charge and without the rules for players
 *         ends: see earthworks_fnc_trenchSpan. An end without a node gets one, or the one that has come
 *         into being there in the meantime
 * Returns: the new site or objNull
 */
params ["_id", "_pos", "_dir", "_up", "_unit", ["_ends", []], ["_checkReach", true], ["_publish", true], ["_model", objNull], ["_joins", []]];
private _pre = _unit isEqualType sideUnknown;
private _def = earthworks_defs get _id;
if (isNil "_def" || {!_pre && {!alive _unit || {_checkReach && {_unit distance2D _pos > earthworks_set_reach + 15}}}}) exitWith { objNull };
private _side = if (_pre) then { _unit } else { side group _unit };
private _trench = (_def get "type") == "trench";
if (_trench) then {
    _ends = _ends apply {
        _x params ["_i", "_np", "_node", "_h", "_base"];
        if (isNull _node) then { _node = (([_np, 0.3, _side, [((earthworks_pieces get (_def get "piece")) get "levels")#_i]] call earthworks_fnc_nodesNear) param [0, [0, objNull]])#1 };
        [_i, _np, _node, _h, if (isNil "_base") then { _h } else { _base }]
    };
};

private _reason = if (_pre) then { "" } else { [_def, _pos, _side] call earthworks_fnc_checkRules };
if (_reason == "" && _trench && {isNil "earthworks_saveBusy"}) then {        // (from a save: it has fitted before)
    _reason = [_def get "piece", _pos, _dir, _up, _ends, _def get "maxSlope", [], _joins] call earthworks_fnc_trenchCheck;
};

private _parts = [];
private _layout = [];       // [part index, class, final position, forward, up, height, mode]
private _radius = 1.5;      // the same way the player's own check measures it (earthworks_fnc_startPlacement)
if (_reason == "" && {!_trench}) then {
    private _basis = [_dir, _up] call earthworks_fnc_basis;
    {
        _x params ["_class", "_offset", "_pdir", "_mode"];
        _class = [_class, _side] call earthworks_fnc_partClass;
        ([_class] call earthworks_fnc_classInfo) params ["_h", "_min", "_max"];
        private _fwd = ((_basis#1) vectorMultiply cos _pdir) vectorAdd ((_basis#0) vectorMultiply sin _pdir);
        private _wp = [_pos, _basis, _offset vectorAdd [0, 0, _h]] call earthworks_fnc_toWorld;
        _layout pushBack [_forEachIndex, _class, _wp, _fwd, _up, _max#2 + _h, _mode];
        _parts pushBack objNull;
        private _reach = (vectorMagnitude [_offset#0, _offset#1, 0]) + 0.5 * (((_max#0) - (_min#0)) max ((_max#1) - (_min#1)));
        _radius = _radius max _reach;
    } forEach (_def get "parts");
};
if (_reason == "" && {!_trench && !_pre} && {[_def, _pos, _radius, objNull] call earthworks_fnc_siteOverlap}
    && {(_def get "snap") == 0 || {(earthworks_sites findIf { !isNull _x && {(_x getVariable ["earthworks_def", ""]) == _id} && {((_x getVariable "earthworks_pose")#0) vectorDistance _pos < 0.6} }) >= 0}}) then {
    _reason = "Something was just placed here";     // two players, or a double click on a slow connection
};
if (_reason != "") exitWith {
    if (_pre) then { earthworks_why = _reason } else { ["earthworks_notify", [_reason, true], _unit] call CBA_fnc_targetEvent };
    objNull
};
private _fob = objNull;
private _paid = 0;
if (!_pre && {!earthworks_set_simple}) then {
    _fob = [_pos, _side] call earthworks_fnc_nearFob;
    if (!earthworks_set_infinite && {(_def get "cost") > 0} && {!isNull _fob}) then {
        _paid = _def get "cost";
        _fob setVariable ["earthworks_supply", (_fob getVariable ["earthworks_supply", 0]) - _paid, true];
    };
};

private _root = createVehicle ["earthworks_point", ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
_root setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
_root setPosASL _pos;
_root addEventHandler ["Deleted", { _this call earthworks_fnc_pointGone }];
_radius = _radius max 2;
if (_trench) then {
    private _piece = earthworks_pieces get (_def get "piece");
    _parts pushBack objNull;
    private _links = (_piece get "ends") apply { objNull };       // the node at each end
    // ways out into the tunnels: join what is there already
    {
        _x params ["", "_np", "", "_h"];
        private _there = ([_np, 0.4, _side, [1]] call earthworks_fnc_nodesNear) select { ([_x#1, _h] call earthworks_fnc_nodeDir) in ([_x#1] call earthworks_fnc_nodeFree) };
        if (_there isNotEqualTo []) then { _x set [2, _there#0#1] };
        _ends = _ends + [_x];
    } forEach (([_def get "piece", _pos, _dir, _up] call earthworks_fnc_portEnds) select { private _i = _x#0; _ends findIf { (_x#0) == _i } < 0 });
    {
        _x params ["_i", "_np", "_node", "_h", "_base"];
        if (isNull _node) then { _node = [_np, _base, _side, _publish, (_piece get "endLevels")#_i] call earthworks_fnc_nodeCreate };
        private _arms = +([_node, "earthworks_arms", []] call earthworks_fnc_nodeGet);
        _arms set [[_node, _h] call earthworks_fnc_nodeDir, _root];
        [_node, "earthworks_arms", _arms] call earthworks_fnc_nodeSet;
        _links set [_i, _node];
    } forEach _ends;
    _root setVariable ["earthworks_links", _links, true];
    { _radius = _radius max (1.6 + (vectorMagnitude [_x#0, _x#1, 0] max vectorMagnitude [_x#2, _x#3, 0])) } forEach ((_piece get "corridor") + (_piece get "rooms"));
};
{ _root setVariable [_x#0, _x#1, true] } forEach [
    ["earthworks_def", _id], ["earthworks_side", _side], ["earthworks_pose", [_pos, _dir, _up]], ["earthworks_radius", _radius],
    ["earthworks_progress", 0], ["earthworks_built", false], ["earthworks_parts", _parts], ["earthworks_fob", _fob]
];
_root setVariable ["earthworks_layout", _layout];
_root setVariable ["earthworks_paid", _paid];        // what comes back when it is dismantled
_root setVariable ["earthworks_builderGroup", if (_pre) then { grpNull } else { group _unit }];
if (!isNull _model) then { _root setVariable ["earthworks_own", _model] };
earthworks_sites = earthworks_sites select { !isNull _x };
earthworks_sites pushBack _root;
if (_publish) then { ["earthworks_sites", [_root]] call earthworks_fnc_listSend };
[_root, 0.02] call earthworks_fnc_srvProgress;
_root
