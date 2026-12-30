/*
 * earthworks_fnc_pieceVertices
 * Finds every terrain vertex that has to go down so the ground clears a trench piece. Every strip
 * has its own depth; a vertex goes as deep as the deepest strip that touches one of its triangles.
 * Params: [strips (world), planePos ASL, planeUp]
 * Returns: [[ix, iy, targetHeight], ...]
 */
params ["_strips", "_pos", "_up"];
private _c = earthworks_cellSize;
private _minX = 1e9; private _minY = 1e9; private _maxX = -1e9; private _maxY = -1e9;
{
    _x params ["_ax", "_ay", "_dx", "_dy", "", "_h"];
    private _r = _h + 0.2;
    _minX = _minX min ((_ax min (_ax + _dx)) - _r);
    _maxX = _maxX max ((_ax max (_ax + _dx)) + _r);
    _minY = _minY min ((_ay min (_ay + _dy)) - _r);
    _maxY = _maxY max ((_ay max (_ay + _dy)) + _r);
} forEach _strips;

// distance between a point and a line
private _ptSeg = {
    params ["_px", "_py", "_ax", "_ay", "_dx", "_dy"];
    private _t = 0 max (1 min (((_px - _ax) * _dx + (_py - _ay) * _dy) / ((_dx * _dx + _dy * _dy) max 1e-6)));
    sqrt ((_ax + _t * _dx - _px) ^ 2 + (_ay + _t * _dy - _py) ^ 2)
};
// depth of the deepest strip that touches a triangle, 0 = none
private _deepest = {
    params ["_tri"];
    private _deep = 0;
    {
        _x params ["_ax", "_ay", "_dx", "_dy", "", "_h", "_depth"];
        if (_depth > _deep) then {
            private _r = _h + 0.15;
            private _bx = _ax + _dx; private _by = _ay + _dy;
            // strip end inside the triangle
            private _found = [_ax, _ay, 0] inPolygon _tri || {[_bx, _by, 0] inPolygon _tri};
            if (!_found) then { {
                private _p = _x;
                private _q = _tri select ((_forEachIndex + 1) % 3);
                private _ex = _q#0 - _p#0; private _ey = _q#1 - _p#1;
                // proper crossing
                private _den = _dx * _ey - _dy * _ex;
                if (abs _den > 1e-6) then {
                    private _s = ((_p#0 - _ax) * _ey - (_p#1 - _ay) * _ex) / _den;
                    private _u = ((_p#0 - _ax) * _dy - (_p#1 - _ay) * _dx) / _den;
                    if (_s >= 0 && _s <= 1 && _u >= 0 && _u <= 1) then { _found = true };
                };
                if (_found) exitWith {};
                if (([_ax, _ay, _p#0, _p#1, _ex, _ey] call _ptSeg) < _r
                    || {([_bx, _by, _p#0, _p#1, _ex, _ey] call _ptSeg) < _r}
                    || {([_p#0, _p#1, _ax, _ay, _dx, _dy] call _ptSeg) < _r}) exitWith { _found = true };
            } forEach _tri };
            if (_found) then { _deep = _depth };
        };
    } forEach _strips;
    _deep
};

private _verts = createHashMap;
for "_ix" from floor (_minX / _c) to floor (_maxX / _c) do {
    for "_iy" from floor (_minY / _c) to floor (_maxY / _c) do {
        private _x0 = _ix * _c; private _y0 = _iy * _c;
        private _x1 = _x0 + _c; private _y1 = _y0 + _c;
        {
            _x params ["_tri", "_keys"];
            private _deep = [_tri] call _deepest;
            if (_deep > 0) then { { _verts set [_x, _deep max (_verts getOrDefault [_x, 0])] } forEach _keys };
        } forEach [
            [[[_x0, _y0, 0], [_x1, _y0, 0], [_x0, _y1, 0]], [[_ix, _iy], [_ix + 1, _iy], [_ix, _iy + 1]]],
            [[[_x1, _y1, 0], [_x0, _y1, 0], [_x1, _y0, 0]], [[_ix + 1, _iy + 1], [_ix, _iy + 1], [_ix + 1, _iy]]]
        ];
    };
};
_pos params ["_px", "_py", "_pz"];
_up params ["_nx", "_ny", "_nz"];
private _out = [];
{
    _x params ["_ix", "_iy"];
    _out pushBack [_ix, _iy, _pz - (_nx * (_ix * _c - _px) + _ny * (_iy * _c - _py)) / _nz - _y / _nz - 0.12];
} forEach _verts;
_out
