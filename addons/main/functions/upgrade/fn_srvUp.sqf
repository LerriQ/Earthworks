/*
 * earthworks_fnc_srvUp  (server, or the editor) - the blueprint of a net or a parapet on a finished trench section
 * It is a site like any other structure (digged, dismantled, repaired the same way), but knows what it hangs on:
 * earthworks_on = [section, side], earthworks_upClass = [class, heading to add]. It goes when the section goes.
 * Params: [definition id, section, side (1 = right, -1 = left edge, 0 = net, 2 = bridge), unit, or a side: built by the mission, free of charge]   Returns: site or objNull
 */
params ["_id", "_host", "_side", "_unit"];
private _pre = _unit isEqualType sideUnknown;
private _def = earthworks_defs get _id;
if (isNil "_def" || {isNull _host} || {!_pre && {!alive _unit || {_unit distance2D _host > earthworks_set_reach + 15}}}) exitWith { objNull };
_side = switch (_def get "up") do { case "net": { 0 }; case "bridge": { 2 }; default { _side } };
private _who = if (_pre) then { _unit } else { side group _unit };
private _reason = [_def, _host, _side, [_who, _host getVariable ["earthworks_side", _who]] select _pre] call earthworks_fnc_upCheck;
private _there = ([_host] call earthworks_fnc_upHas) apply { (_x getVariable "earthworks_on")#1 };
if (_reason != "" && {!_pre || {([_host, _def get "up", _side] call earthworks_fnc_upClass)#0 == ""} || {_side in _there} || {2 in _there} || {_side == 2 && {_there isNotEqualTo []}}}) exitWith {
    if (!_pre) then { ["earthworks_notify", [_reason, true], _unit] call CBA_fnc_targetEvent };
    objNull
};
([_host, _def get "up", _side] call earthworks_fnc_upClass) params ["_class", "_turn"];
(_host getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
private _fob = objNull; private _paid = 0;
if (!_pre && {!earthworks_set_simple}) then {
    _fob = [_pos, _who] call earthworks_fnc_nearFob;
    if (!earthworks_set_infinite && {(_def get "cost") > 0} && {!isNull _fob}) then {
        _paid = _def get "cost";
        _fob setVariable ["earthworks_supply", (_fob getVariable ["earthworks_supply", 0]) - _paid, true];
    };
};
private _root = createVehicle ["earthworks_point", ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
_root setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
_root setPosASL _pos;
_root addEventHandler ["Deleted", { _this call earthworks_fnc_pointGone }];
{ _root setVariable [_x#0, _x#1, true] } forEach [
    ["earthworks_def", _id], ["earthworks_side", _who], ["earthworks_pose", [_pos, _dir, _up]], ["earthworks_radius", [3.4, 8.5] select (((earthworks_pieces get ((earthworks_defs get (_host getVariable "earthworks_def")) get "piece")) get "corridor") findIf { abs (_x#1) > 7 } >= 0)],
    ["earthworks_on", [_host, _side]], ["earthworks_upClass", [_class, _turn]],
    ["earthworks_progress", 0], ["earthworks_built", false], ["earthworks_parts", [objNull]], ["earthworks_fob", _fob]
];
_root setVariable ["earthworks_layout", [[0, _class, _pos, ([_dir + _turn, _up] call earthworks_fnc_basis)#1, _up, 1.3, 0]]];
_root setVariable ["earthworks_paid", _paid];
_root setVariable ["earthworks_builderGroup", if (_pre) then { grpNull } else { group _unit }];
earthworks_sites = earthworks_sites select { !isNull _x };
earthworks_sites pushBack _root;
if (!_pre) then { ["earthworks_sites", [_root]] call earthworks_fnc_listSend };
[_root, 0.02] call earthworks_fnc_srvProgress;
_root
