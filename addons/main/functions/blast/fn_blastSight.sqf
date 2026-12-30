/*
 * earthworks_fnc_blastSight
 * How much of a man in a trench does an explosion see? Everything outside the corridors is earth.
 * Uses the corridors only (earthworks_cells), so it does not matter how the trench models look.
 * Params: [unit or his pose (earthworks_fnc_blastPose), explosion ASL]
 * Returns: -1 = he does not stand in a trench, 0 = covered by earth, 0.33 = head only ... 1 = in the open
 */
params ["_man", "_ex"];
if (_man isEqualType objNull) then { _man = _man call earthworks_fnc_blastPose };
_man params ["_at", "_top", "_low"];
private _c = earthworks_cellSize;
_at params ["_px", "_py", "_pz"];
private _cell = earthworks_cells getOrDefault [[floor (_px / _c), floor (_py / _c)], []];
if (_cell isEqualTo []) exitWith { -1 };
private _ground = [_px, _py] call earthworks_fnc_origHeight;
if (_ground - _pz < 0.35) exitWith { -1 };
private _open = +(_cell#2);
private _rooms = +(_cell param [3, []]);        // dugouts: same data as corridors, but the ground above is still there
private _in = [_px, _py, _open + _rooms] call earthworks_fnc_corridorDist;
if (_in > 0.4) exitWith { -1 };
if (_in > -0.05) then {
    // with his back to the wall he stands a little inside it: look from the edge of the corridor
    private _all = _open + _rooms;
    private _ds = _all apply { [_px, _py, [_x]] call earthworks_fnc_corridorDist };
    (_all select (_ds find selectMin _ds)) params ["_ax", "_ay", "_vx", "_vy", "_l2"];
    private _t = 0 max (1 min (((_px - _ax) * _vx + (_py - _ay) * _vy) / _l2));
    private _to = [_ax + _t * _vx - _px, _ay + _t * _vy - _py, 0];
    private _k = (_in + 0.05) / ((vectorMagnitude _to) max 0.1);
    _px = _px + _k * (_to#0); _py = _py + _k * (_to#1);
};

// all corridors along the line
_ex params ["_x1", "_y1", "_z1"];
private _dx = _x1 - _px; private _dy = _y1 - _py;
private _len = sqrt (_dx * _dx + _dy * _dy);
private _n = ceil (2 * _len / _c);
for "_i" from 1 to _n do {
    private _q = earthworks_cells getOrDefault [[floor ((_px + _dx * _i / _n) / _c), floor ((_py + _dy * _i / _n) / _c)], []];
    if (_q isNotEqualTo []) then {
        { _open pushBackUnique _x } forEach (_q#2);
        { _rooms pushBackUnique _x } forEach (_q param [3, []]);
    };
};

// on or above the ground? The roof of a dugout is ground as well
private _g1 = [_x1, _y1] call earthworks_fnc_origHeight;
private _outside = ([_x1, _y1, _open] call earthworks_fnc_corridorDist) > 0
    && {_z1 > _g1 - 0.2 || {([_x1, _y1, _rooms] call earthworks_fnc_corridorDist) > 0}};
if (_outside && {([_px, _py, _open] call earthworks_fnc_corridorDist) <= 0.4}) then { _rooms = [] };     // no part in this
private _strips = _open + _rooms;

// how far does the line stay in the trench? (0 = at the man, 1 = at the explosion)
private _reach = 0;
if (_len < 0.05) then { _reach = 1 } else {
    private _a = _len * _len;
    private _spans = [];
    {
        _x params ["_ax", "_ay", "_vx", "_vy", "_l2", "_h"];
        private _t0 = 1e6; private _t1 = -1e6;
        {   // round ends
            private _wx = _px - (_x#0); private _wy = _py - (_x#1);
            private _b = _wx * _dx + _wy * _dy;
            private _disc = _b * _b - _a * (_wx * _wx + _wy * _wy - _h * _h);
            if (_disc >= 0) then {
                private _s = sqrt _disc;
                _t0 = _t0 min ((-_b - _s) / _a);
                _t1 = _t1 max ((_s - _b) / _a);
            };
        } forEach [[_ax, _ay], [_ax + _vx, _ay + _vy]];
        // straight part: 0 <= along <= 1 and -h <= across <= h
        private _wx = _px - _ax; private _wy = _py - _ay;
        private _l = sqrt _l2;
        private _s0 = -1e6; private _s1 = 1e6;
        {
            _x params ["_p", "_v", "_lo", "_hi"];
            if (abs _v < 1e-6) then {
                if (_p < _lo || _p > _hi) then { _s1 = -1e7 };
            } else {
                private _q0 = (_lo - _p) / _v; private _q1 = (_hi - _p) / _v;
                _s0 = _s0 max (_q0 min _q1);
                _s1 = _s1 min (_q0 max _q1);
            };
        } forEach [[(_wx * _vx + _wy * _vy) / _l2, (_dx * _vx + _dy * _vy) / _l2, 0, 1], [(_wx * _vy - _wy * _vx) / _l, (_dx * _vy - _dy * _vx) / _l, -_h, _h]];
        if (_s0 <= _s1) then { _t0 = _t0 min _s0; _t1 = _t1 max _s1 };
        if (_t1 > 0 && {_t0 < 1} && {_t0 <= _t1}) then { _spans pushBack [_t0, _t1] };
    } forEach _strips;
    _spans sort true;
    private _gap = 0.03 / _len;
    { if (_x#0 <= _reach + _gap) then { _reach = _reach max (_x#1) } } forEach _spans;
};

private _heights = [_top, (_top + _low) / 2, _low];
if (_reach < 1) then {
    private _bury = {       // drops what the earth at this part of the line hides
        params ["_t", "_bank"];
        private _g = ([_px + _t * _dx, _py + _t * _dy] call earthworks_fnc_origHeight) + _bank;
        _heights = _heights select { _x + (_z1 - _x) * _t > _g };
    };
    if (_outside) then {
        // it burst on top of the ground, whatever the shell went through before
        _z1 = _z1 max (_g1 + 0.1);
        // the promise to the player: head down is safe, only a burst in the air can look into the trench
        if (_z1 < _g1 + 1) then { _heights = _heights select { _x > _ground + 0.3 } };
    } else {
        // in another part of the trench: it has to come up over the edge there first
        private _t = 1; private _s = 0.25 / _len;
        while { _t = _t - _s; _t > _reach && {([_px + _t * _dx, _py + _t * _dy, _strips] call earthworks_fnc_corridorDist) < 0} } do {};
        if (_t > _reach) then { [_t, 0.15] call _bury };
    };
    // over the bank at the edge of his own trench and over the ground just behind it
    {
        private _t = _reach + (_x#0) / _len;
        if (_t < 1 && {_heights isNotEqualTo []}) then { [_t, _x#1] call _bury };
    } forEach [[0.05, 0.1], [0.4, 0.23], [0.8, 0.22], [1.3, 0.1]];
};
if (_rooms isNotEqualTo [] && {_heights isNotEqualTo []}) then {
    // the ceiling of a dugout: the line may not come out through the earth above
    private _m = 1 max ceil (2 * _len * (_reach min 1));
    for "_i" from 0 to _m do {
        private _t = (_reach min 1) * _i / _m;
        private _qx = _px + _t * _dx; private _qy = _py + _t * _dy;
        if (([_qx, _qy, _open] call earthworks_fnc_corridorDist) > 0) then {
            private _g = ([_qx, _qy] call earthworks_fnc_origHeight) - 0.2;
            _heights = _heights select { _x + (_z1 - _x) * _t < _g };
        };
    };
};
count _heights / 3