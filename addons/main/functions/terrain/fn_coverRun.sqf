/*
 * earthworks_fnc_coverRun  (server) - works through the queue of earthworks_fnc_updateCover
 * Params: [seconds it may take]   Returns: everything done?
 */
params ["_budget"];
private _now = _budget > 100;       // a whole system at once: what follows needs the cells at once, events come a frame later
private _c = earthworks_cellSize;
private _stop = diag_tickTime + _budget;
{
    if (diag_tickTime > _stop) exitWith {};
    earthworks_coverQueue deleteAt _x;
    _x params ["_ix", "_iy"];
    private _x0 = _ix * _c - 4; private _y0 = _iy * _c - 4;
    private _x1 = _x0 + _c + 8; private _y1 = _y0 + _c + 8;
    private _used = [[_ix, _iy], [_ix + 1, _iy], [_ix, _iy + 1], [_ix + 1, _iy + 1]] findIf {
        private _v = earthworks_verts getOrDefault [_x, []];
        _v isNotEqualTo [] && {count (_v#1) > 0}
    } >= 0;
    private _jip = format ["earthworks_cell_%1_%2", _ix, _iy];
    if (_used) then {
        private _touches = {
            _x params ["_ax", "_ay", "_dx", "_dy"];
            (_ax max (_ax + _dx)) > _x0 && {(_ax min (_ax + _dx)) < _x1}
                && {(_ay max (_ay + _dy)) > _y0} && {(_ay min (_ay + _dy)) < _y1}
        };
        private _near = []; private _rooms = [];
        {
            _near append ((_y#1) select _touches);
            if ((_y#4) isNotEqualTo []) then { _rooms append ((_y#4) select _touches) };
        } forEach earthworks_dug;
        ([_ix, _iy, _near] call earthworks_fnc_coverCell) params ["_hs", "_tiles"];
        private _cell = [_ix, _iy, _hs, _tiles, _near, _rooms];
        if (_now) then { _cell call earthworks_fnc_showCell; earthworks_grassDirty = true };
        if (!is3DEN) then { ["earthworks_cell", _cell, _jip] call CBA_fnc_globalEventJIP };       // (CBA delivers no events in the editor)
    } else {
        if (_now) then { [_ix, _iy, [], []] call earthworks_fnc_showCell; earthworks_grassDirty = true };
        if (!is3DEN) then {
            [_jip] call CBA_fnc_removeGlobalEventJIP;
            ["earthworks_cell", [_ix, _iy, [], []]] call CBA_fnc_globalEvent;
        };
    };
} forEach (keys earthworks_coverQueue);
if (count earthworks_coverQueue > 0) exitWith { false };
// all tiles are in place, only now move the ground
private _v = keys earthworks_vertQueue;
earthworks_vertQueue = createHashMap;
[_v] call earthworks_fnc_applyTerrain;
{ if (count ((earthworks_verts getOrDefault [_x, [0, createHashMap]])#1) == 0) then { earthworks_verts deleteAt _x } } forEach _v;
earthworks_coverBusy = false;
true
