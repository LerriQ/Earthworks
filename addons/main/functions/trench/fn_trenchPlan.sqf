/*
 * earthworks_fnc_trenchPlan
 * Everything one click places: a single piece, or a zigzag line whose sections turn 60 degrees left
 * and right in turns. Params: like earthworks_fnc_trenchPose, then the number of sections
 * Returns: [[origin ASL, heading, up, ends, definition id if it is another one], ...]
 */
params ["_name", "_aim", "_dir", "_variant", "_side", "_flip", "_run"];
if (_run < 2) exitWith {
    private _args = [_name, _aim, _dir, _variant, _side, _flip];
    // a hideout starts at a trench where there is one, or else at a tunnel. Whoever aims at the floor of a tunnel means that one
    (((earthworks_pieces get _name) getOrDefault ["below", []]) + ["", ""]) params ["_other", "_piece"];
    if (_other == "") exitWith { [_args call earthworks_fnc_trenchPose] };
    private _down = { private _s = ([_piece] + (_args select [1, 5])) call earthworks_fnc_trenchPose; if ((_s#3) isEqualTo []) then { [] } else { [(_s select [0, 4]) + [_other]] } };
    private _plan = if ((_aim call earthworks_fnc_origHeight) - (_aim#2) > 2.2) then _down else { [] };
    if (_plan isNotEqualTo []) exitWith { _plan };
    private _s = _args call earthworks_fnc_trenchPose;
    if ((_s#3) isEqualTo []) then { _plan = call _down };
    [_plan, [_s]] select (_plan isEqualTo [])
};
private _turn = [1, -1] select _flip;
private _node = objNull;
private _at = [_aim#0, _aim#1, [_aim#0, _aim#1] call earthworks_fnc_origHeight];
private _free = [];
{ _free = [_x#1] call earthworks_fnc_nodeFree; if (_free isNotEqualTo []) exitWith { _node = _x#1 } } forEach ([_aim, 3, _side] call earthworks_fnc_nodesNear);
if (!isNull _node) then {
    (_node getVariable "earthworks_node") params ["_np", "_base"];
    _at = _np;
    private _used = []; { if (!isNull _x) then { _used pushBack _forEachIndex } } forEach ([_node, "earthworks_arms", []] call earthworks_fnc_nodeGet);
    // the line runs along "_line", its first section 30 degrees to one side of that
    private _ways = [];
    {
        private _k = _x;
        {
            private _line = _base + 30 * (_k - _x);
            private _off = abs (((_line - _dir + 1260) mod 360) - 180);
            // carry on a zigzag instead of making a straight piece in between
            if (count _used == 1 && {((_k - _used#0 + 12) mod 12) == 6}) then { _off = _off + 20 };
            if (_x != _turn) then { _off = _off + 10 };
            _ways pushBack [round (_off * 10), _k, _x, _line];
        } forEach [1, -1];
    } forEach _free;
    _ways sort true;
    private _i = _variant mod count _ways;
    if (_i < 0) then { _i = _i + count _ways };
    _turn = (_ways#_i)#2;
    _dir = (_ways#_i)#3;
};
private _out = [];
for "_i" from 0 to _run - 1 do {
    private _s = [_name, _at, _node, (_dir + 30 * _turn + 720) mod 360, false, _side] call earthworks_fnc_trenchSpan;
    _out pushBack _s;
    (_s#3#1) params ["", "_next", "_there"];
    _at = _next; _node = _there;
    _turn = -_turn;
    if (!isNull _node && {!(([_node, _dir + 30 * _turn] call earthworks_fnc_nodeDir) in ([_node] call earthworks_fnc_nodeFree))}) exitWith {};
};
_out
