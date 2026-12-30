/*
 * earthworks_fnc_tunnelWays - ways to join two trench nodes below the ground, only by drawing board
 * An entrance starts at either node in one of its free directions, 6 m long. Between their lower ends earthworks_fnc_linkWays
 * looks for tunnels: there every entrance is a node with a section behind it. The node of a tunnel (the way out of a hideout,
 * the end of another tunnel) needs no entrance: the tunnel starts right there.
 * Params: [node A, node B, two corners?]
 * Returns: [[cost, points, sections per leg, [lower end, heading] of the entrance at A, the same at B], ...], best first.
 *          Without an entrance: [the node's position, its base heading, node]
 */
params ["_na", "_nb", ["_more", false]];
private _ends = [[_na, _nb], [_nb, _na]] apply {
    _x params ["_n", "_o"];
    (_n getVariable "earthworks_node") params ["_p", "_base", "", ["_level", 0]];
    private _to = (_o getVariable "earthworks_node")#0;
    if (_level == 1) then { continueWith [[_p distance2D _to, _base, _p, _n, [_n] call earthworks_fnc_nodeFree]] };
    private _list = ([_n] call earthworks_fnc_nodeFree) apply {
        private _h = _base + 30 * _x;
        private _q = [(_p#0) + 6 * sin _h, (_p#1) + 6 * cos _h];
        [_q distance2D _to, _h, _q]
    };
    _list sort true;
    _list select [0, 4]
};
private _out = [];
{
    _x params ["_d1", "_h1", "_q1", ["_n1", objNull], ["_f1", [9, 10, 11, 0, 1, 2, 3]]];
    {
        _x params ["_d2", "_h2", "_q2", ["_n2", objNull], ["_f2", [9, 10, 11, 0, 1, 2, 3]]];
        if (_q1 distance2D _q2 < 2.9) then { continue };
        {
            _x params ["_cost", "_pts", "_ns"];
            // straight on from the stairs is nicer than a corner right behind them
            private _bend = { params ["_a", "_b"]; 0.02 * abs (((_a - _b + 1260) mod 360) - 180) };
            if (isNull _n1) then { _cost = _cost + ([_h1, (_pts#0) getDir (_pts#1)] call _bend) };
            if (isNull _n2) then { _cost = _cost + ([_h2, (_pts select -1) getDir (_pts select -2)] call _bend) };
            _out pushBack [_cost, _pts, _ns, [_q1, _h1, _n1], [_q2, _h2, _n2]];
        } forEach (([_q1, _h1, _f1, _q2, _h2, _f2, _more] call earthworks_fnc_linkWays) select [0, 5]);
    } forEach (_ends#1);
} forEach (_ends#0);
private _order = []; { _order pushBack [_x#0, _forEachIndex] } forEach _out;
_order sort true;
_order apply { _out#(_x#1) }
