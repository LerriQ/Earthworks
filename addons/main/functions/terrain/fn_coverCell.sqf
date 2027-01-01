/*
 * earthworks_fnc_coverCell  (server)
 * Works out which ground tiles are needed to restore the surface of one terrain cell
 * around the dug corridors. Tiles follow the engine's own two triangles per cell.
 * Params: [ix, iy, corridors near the cell]
 * Returns: [[h00, h10, h01, h11], [[shape, half, level, x, y], ...]], see earthworks_fnc_mergeTiles
 */
params ["_ix", "_iy", "_corridors"];
private _c = earthworks_cellSize;
private _tiles = [];
private _hs = [[_ix, _iy], [_ix + 1, _iy], [_ix, _iy + 1], [_ix + 1, _iy + 1]] apply {
    private _v = earthworks_verts getOrDefault [_x, []];
    [_v param [0, if (_v isEqualTo []) then { _x call earthworks_fnc_vertHeight }], (_v param [1, []]) isNotEqualTo [] && {count (_v#1) > 0}]
};
private _core = 0.25;           // the parapet hides the first metres next to the corridor
private _inner = 1.0;
private _x0 = _ix * _c; private _y0 = _iy * _c;

// on a slope a tile is laid out larger than its square (earthworks_fnc_showCell): on a steep one it would reach through the wall of the
// trench. How much larger for both halves and across the diagonal, 1 = not worth a thought
(_hs apply { _x#0 }) params ["_h00", "_h10", "_h01", "_h11"];
private _large = [[_h10 - _h00, _h01 - _h00], [_h11 - _h01, _h11 - _h10], [(_h10 + _h11 - _h00 - _h01) / 2, (_h01 + _h11 - _h00 - _h10) / 2]] apply {
    private _gx = (_x#0) / _c; private _gy = (_x#1) / _c;
    private _k = (1.008 + abs (_gx * _gy)) * sqrt (1 + _gx * _gx + _gy * _gy);
    if (_k > 1.1) then { _k } else { 1 }
};

// _todo entries: [isTriangle, half, level, centreX, centreY, size]
private _todo = [];
private _lower = _hs#0#1 || _hs#1#1 || _hs#2#1; private _upper = _hs#3#1 || _hs#1#1 || _hs#2#1;
if (_lower && _upper && {abs ((_hs#0#0) + (_hs#3#0) - (_hs#1#0) - (_hs#2#0)) <= 0.04}) then {
    _todo pushBack [0, 2, 0, _x0 + _c / 2, _y0 + _c / 2, _c];       // as good as flat: no diagonal
} else {
    if (_lower) then { _todo pushBack [1, 0, 0, _x0 + _c / 2, _y0 + _c / 2, _c] };
    if (_upper) then { _todo pushBack [1, 1, 0, _x0 + _c / 2, _y0 + _c / 2, _c] };
};

while {_todo isNotEqualTo []} do {
    (_todo deleteAt (count _todo - 1)) params ["_tri", "_half", "_lvl", "_mx", "_my", "_s"];
    private _r = _s * 0.5 * (_large#_half);
    private _sg = [1, -1, 1] select _half;
    private _dc = [_mx, _my, _corridors] call earthworks_fnc_corridorDist;
    private _state = 0;         // 0 split, 1 place, 2 skip
    if (_dc - _r * 1.4143 > _core) then {
        _state = 1;
    } else {
        if (_dc + _r * 1.4143 < _inner) then {
            _state = 2;
        } else {
            if (_s <= 2.2) then {
                private _pts = if (_tri == 1) then {
                    [[-1, -1], [1, -1], [-1, 1], [0, -1], [-1, 0], [0, 0], [-0.5, -0.5]]
                } else {
                    [[-1, -1], [1, -1], [-1, 1], [1, 1], [0, -1], [-1, 0], [0, 1], [1, 0], [0, 0]]
                };
                private _bad = _pts findIf {
                    ([_mx + _sg * _r * (_x#0), _my + _sg * _r * (_x#1), _corridors] call earthworks_fnc_corridorDist) < _core
                };
                if (_bad < 0) then { _state = 1 };
            };
        };
    };
    if (_state == 1) then { _tiles pushBack [_tri, _half, _lvl, _mx, _my]; continue };
    if (_state == 2 || _s / 2 < ([0.6, 0.3] select (_large#_half > 1))) then { continue };
    private _q = _s * 0.25; private _n = _lvl + 1; private _t = _s / 2;
    if (_tri == 1) then {
        _todo pushBack [0, _half, _n, _mx - _sg * _q, _my - _sg * _q, _t];
        _todo pushBack [1, _half, _n, _mx + _sg * _q, _my - _sg * _q, _t];
        _todo pushBack [1, _half, _n, _mx - _sg * _q, _my + _sg * _q, _t];
    } else {
        { _todo pushBack [0, _half, _n, _mx + _q * (_x#0), _my + _q * (_x#1), _t] } forEach [[-1, -1], [1, -1], [-1, 1], [1, 1]];
    };
};
_hs = _hs apply { _x#0 };
[_hs, [_tiles, _hs] call earthworks_fnc_mergeTiles]
