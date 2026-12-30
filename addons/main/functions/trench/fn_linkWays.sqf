/*
 * earthworks_fnc_linkWays - ways to join two trench nodes with plain sections, only by drawing board
 * Straight, or with one corner; when asked for, also with two corners. Every node allows directions 30 degrees
 * apart, 5 degrees off at most, and sections at least 90 degrees apart. The two trenches hardly ever lie in the same
 * grid: the difference is shared out over all joints. The corner is put where both legs have exactly the length of
 * sections that exist.
 * Params: [position of node A, its base heading, its free directions, the same three of node B, two corners?]
 * Returns: [[cost, [points from A to B], [sections per leg]], ...], best first
 */
params ["_pa", "_ba", "_fa", "_pb", "_bb", "_fb", ["_more", false]];
_pa = [_pa#0, _pa#1]; _pb = [_pb#0, _pb#1];
private _min = earthworks_lengths#0#0; private _max = (earthworks_lengths select -1)#0;
private _step = 0.25;
private _out = [];
private _wrap = { ((_this + 1260) mod 360) - 180 };
private _dist = _pa distance2D _pb;
private _longest = 2 * _dist + 10;
// a leg of about that many metres: [[number of sections, exact length], ...]
private _fits = {
    params ["_s"];
    private _n = 1 max round (_s / 6);
    if (_s / _n > _max) then { _n = _n + 1 };
    if (_n > 1 && {_s / _n < _min}) then { _n = _n - 1 };
    private _q = _step * _n; private _m = _q * round (_s / _q);
    ([_m, _m - _q, _m + _q] select { _x > _min * _n - 0.01 && {_x < _max * _n + 0.01} }) apply { [_n, _x] }
};
// very short sections only when nothing else fits
private _short = { params ["_n", "_s"]; 1.5 * (0 max (4 - _s / _n)) };

// one corner: from a point with possible headings and what they may be off, to another one
private _two = {
    params ["_p", "_hs", "_tolP", "_q", "_gs", "_tolQ"];
    private _wx = (_q#0) - (_p#0); private _wy = (_q#1) - (_p#1);
    private _d = _p distance2D _q;
    if (_d < 0.5) exitWith { [] };
    private _ex = _wx / _d; private _ey = _wy / _d;
    private _tol = _tolP + _tolQ + 9.6;
    private _r = [];
    {
        private _a = _x;
        {
            private _b = _x;
            private _raw = (_b - _a + 720) mod 360;
            private _k = (round (_raw / 30)) mod 12;
            if (_k < 3 || {_k > 9} || {_k == 6}) then { continue };       // (6 = straight on)
            private _eta = (_raw - 30 * _k) call _wrap;
            private _h = _a + _eta * _tolP / _tol; private _g = _b - _eta * _tolQ / _tol;
            private _ux = sin _h; private _uy = cos _h; private _vx = sin _g; private _vy = cos _g;
            private _cross = _ux * _vy - _uy * _vx;
            if (abs _cross < 0.2) then { continue };
            private _s = (_wx * _vy - _wy * _vx) / _cross; private _t = (_wx * _uy - _wy * _ux) / _cross;
            if (_s < _min - 0.3 || {_t < _min - 0.3} || {_s + _t > _longest}) then { continue };
            private _cx = (_p#0) + _s * _ux; private _cy = (_p#1) + _s * _uy;
            private _best = [];
            {
                _x params ["_n1", "_s1"];
                {
                    _x params ["_n2", "_s2"];
                    private _x0 = (_d * _d + _s1 * _s1 - _s2 * _s2) / (2 * _d);
                    private _y2 = _s1 * _s1 - _x0 * _x0;
                    if (_y2 > 0) then {
                        private _y0 = sqrt _y2;
                        if (((_cx - (_p#0)) * -_ey + (_cy - (_p#1)) * _ex) < 0) then { _y0 = -_y0 };
                        private _c = [(_p#0) + _x0 * _ex - _y0 * _ey, (_p#1) + _x0 * _ey + _y0 * _ex];
                        private _h1 = _p getDir _c; private _h2 = _q getDir _c;
                        private _e1 = abs ((_h1 - _a) call _wrap); private _e2 = abs ((_h2 - _b) call _wrap);
                        private _e3 = abs ((_h2 - _h1 - 30 * _k) call _wrap);
                        if (_e1 <= _tolP && {_e2 <= _tolQ} && {_e3 <= 9.6}) then {
                            private _cost = _s1 + _s2 + 2 + 0.5 * (_n1 + _n2) + 0.15 * (_e1 + _e2 + _e3) + ([0, 1] select (_k in [3, 9]))
                                + ([_n1, _s1] call _short) + ([_n2, _s2] call _short);
                            if (_best isEqualTo [] || {_cost < (_best#0)}) then { _best = [_cost, _c, _n1, _n2] };
                        };
                    };
                } forEach ([_t] call _fits);
            } forEach ([_s] call _fits);
            if (_best isNotEqualTo []) then { _r pushBack _best };
        } forEach _gs;
    } forEach _hs;
    _r
};

private _ha = _fa apply { _ba + 30 * _x }; private _hb = _fb apply { _bb + 30 * _x };
if (_more) then {
    // the first leg from either side, then as above
    {
        _x params ["_p", "_hs", "_q", "_gs", "_swap"];
        {
            private _a = _x;
            {
                private _h = _a + _x;
                {
                    private _s = _x;
                    private _c = [(_p#0) + _s * sin _h, (_p#1) + _s * cos _h];
                    {
                        _x params ["_cost", "_c2", "_n1", "_n2"];
                        private _pts = [_p, _c, _c2, _q]; private _ns = [1, _n1, _n2];
                        if (_swap) then { reverse _pts; reverse _ns };
                        _out pushBack [_cost + _s + 2.5 + 0.15 * abs (_h - _a) + ([1, _s] call _short), _pts, _ns];
                    } forEach ([_c, [3, 4, 5, 6, 7, 8, 9] apply { _h + 180 + 30 * _x }, 9, _q, _gs, 4.8] call _two);
                } forEach [3, 4, 5, 6];
            } forEach [0, -4, 4];
        } forEach _hs;
    } forEach [[_pa, _ha, _pb, _hb, false], [_pb, _hb, _pa, _ha, true]];
} else {
    private _h = _pa getDir _pb;
    if (_dist > _min - 0.13 && {_ha findIf { abs ((_h - _x) call _wrap) <= 4.9 } >= 0} && {_hb findIf { abs ((_h + 180 - _x) call _wrap) <= 4.9 } >= 0}) then {
        private _n = 1 max round (_dist / 6);
        if (_dist / _n > _max + 0.12) then { _n = _n + 1 };
        _out pushBack [_dist, [_pa, _pb], [_n]];
    };
    { _x params ["_cost", "_c", "_n1", "_n2"]; _out pushBack [_cost, [_pa, _c, _pb], [_n1, _n2]] } forEach ([_pa, _ha, 4.8, _pb, _hb, 4.8] call _two);
};
_out sort true;
_out
