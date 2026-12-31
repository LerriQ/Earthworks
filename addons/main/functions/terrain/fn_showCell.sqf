/*
 * earthworks_fnc_showCell  (every machine, through a JIP event per cell)
 * Updates the local ground tiles of one terrain cell. Tiles that did not change are kept,
 * so digging next to an existing trench only touches what is different.
 * Params: [ix, iy, original heights, tiles, corridors nearby, rooms nearby]
 *         empty heights = the cell is back to normal
 */
params ["_ix", "_iy", "_heights", "_tiles", ["_near", []], ["_rooms", []]];
private _key = [_ix, _iy];
earthworks_aiGraph = [];         // the trenches changed, soldiers need a new map of them
earthworks_zonesNew = true;
(earthworks_cells getOrDefault [_key, [[], createHashMap, []]]) params ["", "_old"];
private _new = createHashMap;

if (_heights isNotEqualTo []) then {
    private _c = earthworks_cellSize;
    _heights params ["_h00", "_h10", "_h01", "_h11"];
    private _planes = [
        vectorNormalized [_h00 - _h10, _h00 - _h01, _c],
        vectorNormalized [_h01 - _h11, _h10 - _h11, _c],
        vectorNormalized [(_h00 - _h10 + _h01 - _h11) / 2, (_h00 - _h01 + _h10 - _h11) / 2, _c]     // across the diagonal
    ];
    private _bend = _h00 + _h11 - _h10 - _h01;
    private _x0 = _ix * _c; private _y0 = _iy * _c;
    {
        private _have = _old get _x;
        if (!isNil "_have") then {
            _new set [_x, _have];
            _old deleteAt _x;
        } else {
            _x params ["_tri", "_half", "_lvl", "_mx", "_my"];
            private _n = _planes select _half;
            _n params ["_nx", "_ny", "_nz"];
            private _s = _c / (2 ^ _lvl);
            private _z = switch (_half) do {
                case 0: { _h00 - (_nx * (_mx - _x0) + _ny * (_my - _y0)) / _nz };
                case 1: { _h11 - (_nx * (_mx - _x0 - _c) + _ny * (_my - _y0 - _c)) / _nz };
                // the middle between both planes, for a small square on the diagonal the middle right there
                default { (_h00 + _h10 + _h01 + _h11) / 4 - (_nx * (_mx - _x0 - _c / 2) + _ny * (_my - _y0 - _c / 2)) / _nz + (if (abs _bend <= 0.04) then { 0 } else { _bend / 4 * (_s / _c - 1) }) };
            };
            private _idx = 0 max (5 min round (4 - (ln _s) / (ln 2)));
            private _sg = [1, -1] select (_tri == 1 && _half == 1);
            // a few millimetres of difference stop overlapping edges from flickering
            private _pos = [_mx, _my, _z - 0.003 * (1 + ((round (_mx * 3 + _my * 7)) mod 3))];
            // made up in the air and put down when it is turned and has its size, see earthworks_fnc_putDown
            private _o = createSimpleObject [format ["earthworks_tile_%1%2", earthworks_tileNames select _tri, _idx], _pos vectorAdd [0, 0, 40], true];
            // a square turned onto a slope no longer looks square from above: overlap by that much
            private _grow = 1.008 + abs (_nx * _ny) / (_nz * _nz);
            if (_tri == 1) then {
                // the long edge runs through the centre, so growing alone never closes the diagonal:
                // push the triangle 3 cm across it and grow the other two edges by as much
                _grow = _grow + 0.055 / _s;
                _pos = _pos vectorAdd [0.021 * _sg, 0.021 * _sg, -0.021 * _sg * (_nx + _ny) / _nz];
            };
            _o setVectorDirAndUp [vectorNormalized [0, _sg, -_sg * _ny / _nz], _n];
            _o setObjectScale (_s / ([16, 8, 4, 2, 1, 0.5] select _idx) * _grow / _nz);
            _o setPosWorld _pos;
            _o setObjectTexture [0, surfaceTexture [_mx, _my]];
            if (!isNil "earthworks_groundAll") then { [_o, _s, _idx, _mx, _my, _sg < 0] call earthworks_fnc_groundTile };
            _new set [_x, _o];
        };
    } forEach _tiles;
    earthworks_cells set [_key, [_heights, _new, _near, _rooms]];
} else {
    earthworks_cells deleteAt _key;
};
{ deleteVehicle _y } forEach _old;
