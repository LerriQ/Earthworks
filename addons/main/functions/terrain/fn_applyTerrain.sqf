/*
 * earthworks_fnc_applyTerrain  (server)
 * Recalculates and applies the height of the given vertices from all dug pieces.
 * Vertices are always sent in fixed 4x4 blocks: the engine keeps one JIP entry per
 * unique set of positions, so repeated digging never piles up in the join queue.
 * Params: [[ [ix, iy], ... ]]
 */
params ["_keys"];
private _c = earthworks_cellSize;
private _blocks = createHashMap;
{
    _blocks set [[floor (_x#0 / 4), floor (_x#1 / 4)], true];
} forEach _keys;
{
    private _bx = _x#0 * 4; private _by = _x#1 * 4;
    private _list = [];
    for "_i" from 0 to 3 do {
        for "_j" from 0 to 3 do {
            private _k = [_bx + _i, _by + _j];
            private _v = earthworks_verts getOrDefault [_k, []];
            private _h = if (_v isEqualTo []) then {
                _k call earthworks_fnc_vertHeight
            } else {
                _v params ["_orig", "_wants"];
                private _low = _orig;
                { _low = _low min (_orig + ((_y#0) - _orig) * (_y#1)) } forEach _wants;
                _low
            };
            _list pushBack [_k#0 * _c, _k#1 * _c, _h];
        };
    };
    setTerrainHeight [_list, false];
} forEach (keys _blocks);
