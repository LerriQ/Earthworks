/*
 * earthworks_fnc_trenchPose
 * Where a trench piece would go when aiming at a point. Near a node with a free direction it starts
 * there, in the direction closest to the heading; variant steps through the other ones.
 * Params: [piece name, aim position ASL, heading, variant, side, other side forward?]
 * Returns: [origin ASL, heading, up, ends, id], see earthworks_fnc_trenchSpan
 */
params ["_name", "_aim", "_dir", "_variant", "_side", ["_flip", false]];
private _levels = (earthworks_pieces get _name) get "levels";
private _count = count _levels;
if (_count == 0) exitWith {
    [[_aim#0, _aim#1, [_aim#0, _aim#1] call earthworks_fnc_origHeight], _dir, [_aim#0, _aim#1, 2] call earthworks_fnc_groundNormal, []]
};
private _free = [];
private _near = [_aim, 3, _side, _levels] call earthworks_fnc_nodesNear;
private _snap = _near findIf { _free = [_x#1] call earthworks_fnc_nodeFree; _free isNotEqualTo [] };
if (_snap >= 0) exitWith {
    private _node = (_near select _snap)#1;
    (_node getVariable "earthworks_node") params ["_np", "_base"];
    _near = _free apply { cos (_base + 30 * _x - _dir) };
    private _i = ((_near find selectMax _near) + _variant) mod count _free;
    if (_i < 0) then { _i = _i + count _free };
    [_name, _np, _node, (_base + 30 * (_free select _i)) mod 360, _flip, _side] call earthworks_fnc_trenchSpan
};
if (_count == 1 || {!(0 in _levels)}) exitWith {         // these only exist as part of a trench or tunnel
    [[_aim#0, _aim#1, [_aim#0, _aim#1] call earthworks_fnc_origHeight], _dir, [_aim#0, _aim#1, 2] call earthworks_fnc_groundNormal, []]
};
((earthworks_pieces get _name) get "connectors") params ["_c0", "_c1"];
private _half = earthworks_arm + (_c0 distance2D _c1) / 2;
private _a = [_aim#0 - _half * sin _dir, _aim#1 - _half * cos _dir];
_a pushBack (_a call earthworks_fnc_origHeight);
[_name, _a, objNull, (_dir + 720) mod 360, _flip, _side] call earthworks_fnc_trenchSpan
