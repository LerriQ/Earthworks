/*
 * earthworks_fnc_digPiece  (server)
 * Opens, deepens or closes the hole that belongs to a trench piece.
 * Params: [object, stage 0..1]   0 closes the hole again and restores the ground
 */
params ["_obj", "_stage"];
private _c = earthworks_cellSize;
private _id = _obj getVariable ["earthworks_id", -1];
if (_id < 0) then {
    earthworks_nextId = earthworks_nextId + 1;
    _id = earthworks_nextId;
    _obj setVariable ["earthworks_id", _id];
};
private _rec = earthworks_dug getOrDefault [_id, []];
private _coverChanged = false;
private _verts = [];

if (_stage <= 0) then {
    if (_rec isEqualTo []) exitWith {};
    _verts = _rec#2;
    { ((earthworks_verts get _x)#1) deleteAt _id } forEach _verts;
    earthworks_dug deleteAt _id;
    _coverChanged = true;
} else {
    if (_rec isEqualTo []) then {
        private _def = earthworks_pieces get (_obj getVariable ["earthworks_piece", ""]);
        private _corr = [_obj, _def get "corridor"] call earthworks_fnc_worldCorridors;
        private _rooms = [_obj, _def get "rooms"] call earthworks_fnc_worldCorridors;      // lowered as well, but the ground above stays
        private _list = [_corr + _rooms, getPosWorld _obj, vectorUp _obj] call earthworks_fnc_pieceVertices;
        {
            _x params ["_ix", "_iy", "_want"];
            private _k = [_ix, _iy];
            private _v = earthworks_verts getOrDefault [_k, []];
            if (_v isEqualTo []) then {
                _v = [_k call earthworks_fnc_vertHeight, createHashMap];
                earthworks_verts set [_k, _v];
            };
            (_v#1) set [_id, [_want min (_v#0), _stage]];
            _verts pushBack _k;
        } forEach _list;
        _rec = [_obj, _corr, _verts, _stage, _rooms];
        earthworks_dug set [_id, _rec];
        _coverChanged = true;
    } else {
        if ((_rec#3) == _stage) exitWith {};
        _verts = _rec#2;
        { (((earthworks_verts get _x)#1) get _id) set [1, _stage] } forEach _verts;
        _rec set [3, _stage];
    };
};
if (_verts isEqualTo []) exitWith {};

private _keys = [];
if (_coverChanged) then {
    private _cells = createHashMap;
    {
        _x params ["_ix", "_iy"];
        { _cells set [_x, true] } forEach [[_ix, _iy], [_ix - 1, _iy], [_ix, _iy - 1], [_ix - 1, _iy - 1]];
    } forEach _verts;
    _keys = keys _cells;
};
[_keys, _verts] call earthworks_fnc_updateCover;
