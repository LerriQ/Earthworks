/*
 * earthworks_fnc_trenchProgress  (server)
 * Applies building progress to a trench. Up to 20% only the spoil heaps rise (shown by the
 * clients), then the ground opens and is dug deeper step by step. Params: [root, progress 0..1]
 */
params ["_root", "_p"];
private _obj = _root getVariable ["earthworks_model", objNull];
private _nodes = _root getVariable ["earthworks_links", []];
private _open = _root getVariable ["earthworks_open", false];
private _was = _root getVariable ["earthworks_stage", 0];
private _own = _root getVariable ["earthworks_own", objNull];        // (editor: the object the mission maker placed is the model)
private _update = { if (isNil "earthworks_batch") then { { [_x] call earthworks_fnc_updateNode } forEach _nodes } else { { earthworks_batch pushBackUnique _x } forEach _nodes } };
private _stage = if (_p < 0.2) then { 0 } else { if (_p >= 0.97) then { 1 } else { 0.25 + 0.2 * floor ((_p - 0.2) / 0.2) } };
private _piece = earthworks_pieces get ((earthworks_defs get (_root getVariable "earthworks_def")) get "piece");
// A tunnel is there when it is finished: from above nothing can be seen of it, and from inside the half dug ground would
// lie there in bright daylight. Until then the earth wall of its neighbour stays
if ((_piece get "corridor") isEqualTo []) then { _stage = [0, 1] select (_p >= 0.97) };
// ground tiles lie over a room: with less than a metre of air below them the engine lifts people out on top
if (_stage > 0 && {(_piece get "rooms") isNotEqualTo []}) then { _stage = 0.5 + 0.5 * _stage };
if (_stage == _was) exitWith {};
_root setVariable ["earthworks_stage", _stage];
if (_stage < _was && {!is3DEN}) then {
    private _things = [(_root getVariable "earthworks_pose")#0, (_root getVariable ["earthworks_radius", 4]) + 5] call earthworks_fnc_thingsIn;
    // (when the ground has moved, and once more for who got it late)
    if (_things isNotEqualTo []) then {
        { [{ [{ !earthworks_coverBusy }, { ["earthworks_out", [_this], _this] call CBA_fnc_targetEvent }, _this] call CBA_fnc_waitUntilAndExecute }, _things, _x] call CBA_fnc_waitAndExecute } forEach [0.3, 2];
    };
};

if (_stage > 0) then {
    if (!_open) then {
        _root setVariable ["earthworks_open", true];
        _obj = [(earthworks_defs get (_root getVariable "earthworks_def")) get "piece", _root getVariable "earthworks_pose", _own] call earthworks_fnc_createPiece;
        _root setVariable ["earthworks_model", _obj];
        _root setVariable ["earthworks_parts", [_obj], true];
        [_obj, true] call earthworks_fnc_clearGround;
        ["earthworks_lift", [(_root getVariable "earthworks_pose")#0, (_root getVariable ["earthworks_radius", 4]) + 6]] call CBA_fnc_globalEvent;
    };
    [_obj, _stage] call earthworks_fnc_digPiece;
    [_obj, _stage == 1] call earthworks_fnc_pieceProps;
    call _update;
    if (!_open && {isNil "earthworks_batch"}) then { [(_root getVariable "earthworks_pose")#0] call earthworks_fnc_rampFit };
} else {
    _root setVariable ["earthworks_open", false];
    call _update;
    [_obj, 0] call earthworks_fnc_digPiece;
    [_obj, false] call earthworks_fnc_clearGround;
    if (isNull _own) then { deleteVehicle _obj };
    _root setVariable ["earthworks_parts", [objNull], true];
};
