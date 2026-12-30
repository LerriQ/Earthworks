/*
 * earthworks_fnc_origHeight
 * Ground height as it was before any digging (ASL). Works on every machine.
 * Params: [x, y]
 */
params ["_x0", "_y0"];
private _c = earthworks_cellSize;
private _ix = floor (_x0 / _c);
private _iy = floor (_y0 / _c);
private _cell = earthworks_cells getOrDefault [[_ix, _iy], []];
if (_cell isEqualTo [] && {count earthworks_base == 0}) exitWith { getTerrainHeightASL [_x0, _y0] };
if (_cell isEqualTo []) then {
    _cell = [[[_ix, _iy], [_ix + 1, _iy], [_ix, _iy + 1], [_ix + 1, _iy + 1]] apply { earthworks_base getOrDefault [_x, getTerrainHeight [(_x#0) * _c, (_x#1) * _c]] }];
};
(_cell#0) params ["_h00", "_h10", "_h01", "_h11"];
private _fx = _x0 / _c - _ix;
private _fy = _y0 / _c - _iy;
if (_fx + _fy <= 1) then {
    _h00 + _fx * (_h10 - _h00) + _fy * (_h01 - _h00)
} else {
    _h11 + (1 - _fx) * (_h01 - _h11) + (1 - _fy) * (_h10 - _h11)
}
