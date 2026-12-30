/*
 * earthworks_fnc_prePlan - which sections placed in the editor belong together?
 * They only know their own place and heading. Ends that lie within 0.6 m share a node, which gets the
 * average place and a base heading in the middle of what its sections want: they may be up to 5 degrees off, one way
 * and the other at a corner that joins two trenches. Sections that are not certain to fit join the others, but move nothing. Neither do
 * the lengths that join two trenches: theirs is only right to a few centimetres.
 * Changes nothing in the world. Params: [[definition id, x, y, heading, certain?], ...]
 * Returns: [nodes [[position ASL, base heading, level (0 = trench, 1 = tunnel)], ...], sections], a section is a reason why not (string) or
 *          [origin ASL, heading, up, [[connector, node index, heading from the node], ...]]
 * The ways out of the hideouts into the tunnels have nodes as well. Those are where the hideout wants them: tunnels follow
 */
params ["_list"];
private _spots = [];        // [sum of x, sum of y, number, headings, 0 = only such that move nothing, level]
private _near = {
    params ["_p", "_reach", "_level"];
    private _i = -1;
    {
        private _d = [(_x#0) / (_x#2), (_x#1) / (_x#2)] distance2D _p;
        if (_d < _reach && {(_x#5) == _level}) then { _reach = _d; _i = _forEachIndex };
    } forEach _spots;
    _i
};
private _piece = { earthworks_pieces getOrDefault [(earthworks_defs getOrDefault [_this, createHashMap]) getOrDefault ["piece", ""], createHashMap] };
private _ends = _list apply { [] };
{ private _pass = _x; {
    _x params ["_id", "_x0", "_y0", "_dir", "_sure"];
    private _conns = (_id call _piece) getOrDefault ["connectors", []];
    private _joint = "TrenchLen" in _id || {"TunnelLen" in _id};
    // first what is certain and has a length of its own, then the joints between them, then the rest
    if (([2, [0, 1] select _joint] select _sure) == _pass && {count _conns > 1}) then {
        private _half = earthworks_arm + ((_conns#0) distance2D (_conns#1)) / 2;
        // the rear end first
        _ends set [_forEachIndex, [[1, -1, _dir], [0, 1, _dir + 180]] apply {
            _x params ["_c", "_way", "_h"];
            private _p = [_x0 + _way * _half * sin _dir, _y0 + _way * _half * cos _dir];
            private _level = ((_id call _piece) get "levels")#_c;
            private _i = [_p, 0.6, _level] call _near;
            private _new = _i < 0;
            private _weak = _joint || !_sure;
            if (_new) then { _i = _spots pushBack [0, 0, 0, [], [1, 0] select _weak, _level] };
            private _s = _spots#_i;
            if (_new || !_weak || {(_s#4) == 0}) then { { _s set [_forEachIndex, (_s#_forEachIndex) + _x] } forEach [_p#0, _p#1, 1] };
            if (_new || _sure || {(_s#4) == 0}) then { (_s#3) pushBack _h };
            [_c, _i]
        }];
    };
} forEach _list } forEach [0, 1, 2];
private _nodes = _spots apply {
    private _p = [(_x#0) / (_x#2), (_x#1) / (_x#2)];
    _p pushBack (_p call earthworks_fnc_origHeight);
    private _first = _x#3#0;
    private _off = (_x#3) apply { ((_x - _first + 735) mod 30) - 15 };
    [_p, (_first + (selectMin _off + selectMax _off) / 2 + 720) mod 30, _x#5]
};
private _make = {            // params: number of the section
    params ["_nr"];
    (_list#_nr) params ["_id", "_x0", "_y0", "_dir"];
    private _data = _id call _piece;
    private _name = (earthworks_defs getOrDefault [_id, createHashMap]) getOrDefault ["piece", ""];
    private _e = _ends#_nr;
    if (count _data == 0) exitWith { "Unknown section" };
    private _conns = _data get "connectors";
    if (_conns isEqualTo []) exitWith {
        [[_x0, _y0, [_x0, _y0] call earthworks_fnc_origHeight], _dir, [_x0, _y0, 2] call earthworks_fnc_groundNormal, []]
    };
    if (count _conns == 1) exitWith {
        // these only exist as part of a trench: the node lies in front of their entrance
        (_conns#0) params ["_cx", "_cy", "_cd"];
        private _h = (_dir + _cd + 180) mod 360;
        private _p = [_x0 + _cx * cos _dir + _cy * sin _dir - earthworks_arm * sin _h, _y0 - _cx * sin _dir + _cy * cos _dir - earthworks_arm * cos _h];
        private _i = [_p, 0.9, (_data get "levels")#0] call _near;
        if (_i < 0) exitWith { ["Move it to the node of a trench", "Move it to the node of a tunnel"] select ((_data get "levels")#0) };
        private _np = (_nodes#_i)#0;
        ([_name, _np, [(_np#0) + 3 * sin _h, (_np#1) + 3 * cos _h], false] call earthworks_fnc_sectionPose) + [[[0, _i, _h]]]
    };
    private _a = (_nodes#(_e#0#1))#0; private _b = (_nodes#(_e#1#1))#0;
    ([_name, _a, _b, false] call earthworks_fnc_sectionPose) + [[[1, _e#0#1, _a getDir _b], [0, _e#1#1, _b getDir _a]]]
};
private _secs = _list apply { [] };
private _rest = [];
{
    private _data = (_x#0) call _piece;
    if ((_data getOrDefault ["ports", []]) isEqualTo []) then { _rest pushBack _forEachIndex; continue };
    private _s = [_forEachIndex] call _make;
    if (_s isEqualType []) then {
        {
            _x params ["_end", "_np", "", "_h", "_base"];
            private _i = [_np, 0.9, 1] call _near;
            if (_i < 0) then {
                _i = _nodes pushBack [_np, _base, 1];
                _spots pushBack [_np#0, _np#1, 1, [_h], 1, 1];
            } else { _nodes set [_i, [_np, _base, 1]] };
            (_s#3) pushBack [_end, _i, _h];
        } forEach ([(earthworks_defs get (_x#0)) get "piece", _s#0, _s#1, _s#2] call earthworks_fnc_portEnds);
    };
    _secs set [_forEachIndex, _s];
} forEach _list;
{ _secs set [_x, [_x] call _make] } forEach _rest;
[_nodes, _secs]
