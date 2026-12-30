/*
 * earthworks_fnc_grassUpdate  (client, every frame)
 * Follows the dug cells and the setting, then adds and removes cutters, about 1.5 ms per frame.
 */
private _radius = missionNamespace getVariable ["earthworks_set_grassRadius", 25];
if (earthworks_grassDirty || {_radius != earthworks_grassRadius}) then {
    earthworks_grassDirty = false;
    private _want = createHashMap;
    if (_radius > 0) then {
        private _c = earthworks_cellSize;
        { _x params ["_ix", "_iy"]; _want set [[floor ((_ix + 0.5) * _c / 8), floor ((_iy + 0.5) * _c / 8)], true] } forEach keys earthworks_cells;
    };
    // another radius: take every block away and lay it out again
    if (_radius != earthworks_grassRadius) then {
        earthworks_grassRadius = _radius;
        earthworks_grassTodo = [];
        { earthworks_grassTodo pushBack [_x, false] } forEach keys earthworks_grassBlocks;
        { earthworks_grassTodo pushBack [_x, true] } forEach keys _want;
    } else {
        earthworks_grassTodo = [];
        { if !(_x in _want) then { earthworks_grassTodo pushBack [_x, false] } } forEach keys earthworks_grassBlocks;
        { if !(_x in earthworks_grassBlocks) then { earthworks_grassTodo pushBack [_x, true] } } forEach keys _want;
    };
};
if (earthworks_grassTodo isEqualTo [] && {earthworks_grassMake isEqualTo []} && {earthworks_grassKill isEqualTo []} && {count earthworks_grassTouch == 0}) exitWith {};

// cutter radius is 5.4 m: a hexagonal grid this wide leaves no gap
#define DX 8.5
#define DY 7.4
private _stop = diag_tickTime + 0.0015;

while { earthworks_grassTodo isNotEqualTo [] && {diag_tickTime < _stop} } do {
    (earthworks_grassTodo deleteAt 0) params ["_block", "_add"];
    if (_add) then {
        _block params ["_bx", "_by"];
        private _cx = _bx * 8 + 4; private _cy = _by * 8 + 4;
        private _points = [];
        for "_j" from ceil ((_cy - _radius) / DY) to floor ((_cy + _radius) / DY) do {
            private _w = sqrt (0 max (_radius * _radius - (_j * DY - _cy) ^ 2));
            private _off = (abs _j % 2) * DX / 2;
            for "_i" from ceil ((_cx - _w - _off) / DX) to floor ((_cx + _w - _off) / DX) do {
                private _k = [_i, _j];
                _points pushBack _k;
                private _n = earthworks_grassUse getOrDefault [_k, 0];
                earthworks_grassUse set [_k, _n + 1];
                if (_n == 0) then { earthworks_grassMake pushBack _k };
            };
        };
        earthworks_grassBlocks set [_block, _points];
    } else {
        {
            private _n = (earthworks_grassUse get _x) - 1;
            if (_n > 0) then { earthworks_grassUse set [_x, _n] } else {
                earthworks_grassUse deleteAt _x;
                earthworks_grassKill pushBack _x;
            };
        } forEach (earthworks_grassBlocks deleteAt _block);
    };
};
// the lists are only complete once every block has been looked at
if (earthworks_grassTodo isNotEqualTo []) exitWith {};

while { earthworks_grassMake isNotEqualTo [] && {diag_tickTime < _stop} } do {
    private _k = earthworks_grassMake deleteAt (count earthworks_grassMake - 1);
    if (_k in earthworks_grassUse && {!(_k in earthworks_grassCutters)}) then {
        _k params ["_i", "_j"];
        private _p = [_i * DX + (abs _j % 2) * DX / 2, _j * DY, 0];
        // deep below everything: the flat disc counts as a walkable surface for scripts, on a slope it would
        // stick out by a metre and previews would be placed on it. It cuts just as well from down there
        _p set [2, (getTerrainHeightASL _p) - 6];
        private _o = createSimpleObject ["A3\Structures_F\System\ClutterCutter_large_F.p3d", _p, true];
        earthworks_grassCutters set [_k, _o];
    };
};

private _c = earthworks_cellSize;
while { earthworks_grassKill isNotEqualTo [] && {diag_tickTime < _stop} } do {
    private _k = earthworks_grassKill deleteAt (count earthworks_grassKill - 1);
    if (!(_k in earthworks_grassUse) && {_k in earthworks_grassCutters}) then {
        private _o = earthworks_grassCutters deleteAt _k;
        private _p = getPosWorld _o;
        deleteVehicle _o;
        private _ix = round ((_p#0) / _c); private _iy = round ((_p#1) / _c);
        for "_a" from -1 to 1 do { for "_b" from -1 to 1 do { earthworks_grassTouch set [[_ix + _a, _iy + _b], true] } };
    };
};

// Arma only grows the grass back where the terrain is set again: write the heights as they are.
// Never in multiplayer: setTerrainHeight reaches everybody, so a client could overwrite what the
// server is digging at that moment. There the ground stays bare after a trench is filled in.
if (isMultiplayer) exitWith { earthworks_grassTouch = createHashMap };
if (earthworks_grassKill isEqualTo [] && {count earthworks_grassTouch > 0}) then {
    private _verts = (keys earthworks_grassTouch) select [0, 200];
    setTerrainHeight [_verts apply {
        earthworks_grassTouch deleteAt _x;
        private _px = (_x#0) * _c; private _py = (_x#1) * _c;
        [_px, _py, getTerrainHeight [_px, _py]]
    }, false];
};
