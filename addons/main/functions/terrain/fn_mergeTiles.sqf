/*
 * earthworks_fnc_mergeTiles  (server) - joins small ground tiles of one cell: halves on the diagonal become squares, squares
 * that lie side by side in the same plane become one tile
 * Params: [tiles of earthworks_fnc_coverCell, [h00, h10, h01, h11]]
 * Returns: tiles [[shape, half (2 = across the diagonal), level, x, y], ...]
 */
params ["_tiles", "_heights"];
private _c = earthworks_cellSize;
_heights params ["_h00", "_h10", "_h01", "_h11"];
// how far the cell is from being flat. A square across the diagonal lies at most a quarter of that beside the ground, less when it is small
private _bend = abs (_h00 + _h11 - _h10 - _h01);
private _out = []; private _blocks = createHashMap; private _halves = createHashMap;
{
    _x params ["_tri", "_half", "_lvl", "_mx", "_my"];
    private _s = _c / (2 ^ _lvl);
    if (_tri == 1) then {
        if (_bend * _s / _c > 0.04) then { _out pushBack _x; continue };
        private _k = [_lvl, _mx, _my];
        if (_k in _halves) then { _halves deleteAt _k; _tri = 0; _half = 2 } else { _halves set [_k, _x]; continue };
    };
    private _i = floor (_mx / _s); private _j = floor (_my / _s);
    private _bi = floor (_i / 4); private _bj = floor (_j / 4);
    private _b = _blocks getOrDefault [[_lvl, _half, _bi, _bj], [], true];
    if (_b isEqualTo []) then { _b resize [16, false] };
    _b set [_i - 4 * _bi + 4 * (_j - 4 * _bj), true];
} forEach _tiles;
{ _out pushBack _y } forEach _halves;
{
    _x params ["_lvl", "_half", "_bi", "_bj"];
    private _b = _y; private _left = { _x } count _b;
    private _s = _c / (2 ^ _lvl);
    private _put = { params ["_code", "_f"]; _out pushBack [_code, _half, _lvl, (4 * _bi + (_f mod 4) + 0.5) * _s, (4 * _bj + floor (_f / 4) + 0.5) * _s] };
    if (_left > 1) then {
        // on a slope a tile is a little larger than its squares, more so far from its origin: no long ones there
        private _gx = 0; private _gy = 0;
        switch (_half) do { case 0: { _gx = _h10 - _h00; _gy = _h01 - _h00 }; case 1: { _gx = _h11 - _h01; _gy = _h11 - _h10 }; default { _gx = (_h10 + _h11 - _h00 - _h01) / 2; _gy = (_h01 + _h11 - _h00 - _h10) / 2 } };
        _gx = _gx / _c; _gy = _gy / _c;
        private _reach = 0.15 / (_s * ((1.008 + abs (_gx * _gy)) * sqrt (1 + _gx * _gx + _gy * _gy) - 1));
        {
            _x params ["_code", "_fields", "_far"];
            if (_left < count _fields || {_far > _reach} || {_fields findIf { !(_b select _x) } >= 0}) then { continue };
            { _b set [_x, false] } forEach _fields;
            _left = _left - count _fields;
            [_code, _fields#0] call _put;
            if (_left < 2) then { break };
        } forEach earthworks_tileShapes;
    };
    { if (_x) then { [0, _forEachIndex] call _put } } forEach _b;
} forEach _blocks;
_out
