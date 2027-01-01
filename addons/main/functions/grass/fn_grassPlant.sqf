/*
 * earthworks_fnc_grassPlant  (client, every frame)
 * The ground beside a trench and above a tunnel is lower than it looks, and the game's grass is down there with it: a bare patch.
 * So the map's own plants grow on our ground tiles near the player, as many as anywhere else, in the same places every time.
 * One terrain cell per frame, about 1 ms. Only looks, only here: AI does not know them.
 */
#define PLANT_FAR 60
#define PLANT_MOST 2500
private _much = [0, 1] select (earthworks_set_plants > earthworks_plantOdd && {getTerrainGrid < 45});       // (whoever has switched off the game's grass gets none here)
private _c = positionCameraToWorld [0, 0, 0];
if (earthworks_plantMuch != _much) then {
    earthworks_plantMuch = _much;
    { { deleteVehicle _x } forEach (_y#0) } forEach earthworks_plants;
    earthworks_plants = createHashMap; earthworks_plantRound = []; earthworks_plantNo = 0; earthworks_plantNext = 0;
};
if (earthworks_plantRound isEqualTo []) then {
    if (diag_tickTime < earthworks_plantNext || {_much <= 0 && {count earthworks_plants == 0}}) exitWith {};
    earthworks_plantNext = diag_tickTime + 0.4;
    // what is far away or whose ground is gone
    private _gone = [];
    { if (isNull (_y#1) || {_c distance2D [_x#3, _x#4] > PLANT_FAR + 12}) then { _gone pushBack _x } } forEach earthworks_plants;
    { private _e = earthworks_plants deleteAt _x; earthworks_plantNo = earthworks_plantNo - count (_e#0); { deleteVehicle _x } forEach (_e#0) } forEach _gone;
    if (_much <= 0) exitWith {};
    // nothing grows through a bridge or a bank of earth: [section, half its length, from, to (metres to its right)]. Where one is new, the ground is planted again
    private _over = [];
    {
        if (isNull _x || {!(_x getVariable ["earthworks_built", false])}) then { continue };
        private _up = (earthworks_defs getOrDefault [_x getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["up", ""];
        if !(_up in ["bank", "bridge"]) then { continue };
        (_x getVariable ["earthworks_on", [objNull, 0]]) params ["_host", "_side"];
        if (isNull _host || {_host distance2D _c > PLANT_FAR + 12}) then { continue };
        (_x getVariable "earthworks_pose") params ["_p", "_d"];
        _over pushBack ([_p#0, _p#1, _d, 3] + (if (_up == "bridge") then { [-4.4, 4.4] } else { [[-2.3, -1], [1, 2.3]] select (_side > 0) }));
    } forEach earthworks_near;
    {
        _x params ["_px", "_py"];
        private _gone = (keys earthworks_plants) select { [_x#3, _x#4] distance2D [_px, _py] < 9 };
        { private _e = earthworks_plants deleteAt _x; earthworks_plantNo = earthworks_plantNo - count (_e#0); { deleteVehicle _x } forEach (_e#0) } forEach _gone;
    } forEach ((_over - earthworks_plantOver) + (earthworks_plantOver - _over));
    earthworks_plantOver = _over;
    private _s = earthworks_cellSize;
    { private _far = _c distance2D [((_x#0) + 0.5) * _s, ((_x#1) + 0.5) * _s]; if (_far < PLANT_FAR + _s) then { earthworks_plantRound pushBack [_far, _x] } } forEach earthworks_cells;
    earthworks_plantRound sort false;       // the nearest last
};
if (earthworks_plantRound isEqualTo []) exitWith {};
private _stop = diag_tickTime + 0.001;
private _cell = earthworks_cells getOrDefault [(earthworks_plantRound select -1)#1, []];
private _done = true;
if (_cell isNotEqualTo []) then {
    _cell params ["", "_tiles", "_near", ["_rooms", []]];
    {
        if (diag_tickTime > _stop) exitWith { _done = false };
        if (!(_x in earthworks_plants) && {!isNull _y} && {_c distance2D [_x#3, _x#4] < PLANT_FAR} && {earthworks_plantNo < PLANT_MOST}) then {
            _x params ["_tri", "_half", "_lvl", "_mx", "_my"];
            private _list = [];
            private _kinds = [surfaceType [_mx, _my]] call earthworks_fnc_grassKinds;
            if (_kinds isNotEqualTo []) then {
                private _s = earthworks_cellSize / (2 ^ _lvl);
                private _seed = (_mx * 13.1 + _my * 170.11 + _tri * 7 + _half * 3) mod 100000; private _nr = 0;
                // always the same numbers at the same place, without a pattern
                private _chance = { _nr = _nr + 1; abs ((sin (_seed * 57.29 + _nr * 7919.17)) * 43758.5453) mod 1 };
                private _fields = earthworks_tileFields#_tri; private _org = _fields#0;
                private _n = _s * _s * (if (_tri == 1) then { 0.5 } else { count _fields }) * earthworks_plantPer;
                _n = floor (_n + call _chance);     // the fraction is decided by the place
                private _at = getPosWorld _y; private _up = vectorUp _y;
                private _sg = [1, -1, 1] select _half;
                for "_i" from 1 to _n do {
                    private _u = call _chance; private _v = call _chance;
                    if (_tri == 1 && {_u + _v > 1}) then { _u = 1 - _u; _v = 1 - _v };
                    private _dx = _sg * (_u - 0.5) * _s; private _dy = _sg * (_v - 0.5) * _s;
                    if (_tri > 1) then { private _f = _fields select floor ((count _fields) * call _chance); _dx = _dx + _s * (_f#0 - _org#0); _dy = _dy + _s * (_f#1 - _org#1) };
                    private _r = call _chance; private _h = 360 * call _chance; private _grow = call _chance;
                    private _k = _kinds findIf { _r = _r - (_x#1); _r <= 0 };       // (what is left over stays bare, as in the game)
                    if (_k >= 0 && {([_mx + _dx, _my + _dy, _near] call earthworks_fnc_corridorDist) > 1.75} && {!isOnRoad [_mx + _dx, _my + _dy, 0]} && {earthworks_plantOver findIf {
                        _x params ["_px", "_py", "_d", "_half", "_from", "_to"];
                        private _ex = _mx + _dx - _px; private _ey = _my + _dy - _py;
                        private _right = _ex * cos _d - _ey * sin _d;
                        _right > _from && {_right < _to} && {abs (_ex * sin _d + _ey * cos _d) < _half}
                    } < 0}) then {
                        (_kinds#_k) params ["_model", "", "_small", "_large"];
                        private _p = _at vectorAdd [_dx, _dy, -((_up#0) * _dx + (_up#1) * _dy) / (_up#2)];
                        private _g = createSimpleObject [_model, _p, true];
                        private _size = _small + (_large - _small) * _grow;
                        _g setVectorDirAndUp [vectorNormalized [sin _h, cos _h, -((sin _h) * (_up#0) + (cos _h) * (_up#1)) / (_up#2)], _up];
                        _g setPosWorld (_p vectorAdd (_up vectorMultiply (((boundingCenter _g)#2) * _size)));       // (they stand on the origin of their model)
                        _g setObjectScale _size;
                        _list pushBack _g;
                    };
                };
            };
            earthworks_plants set [_x, [_list, _y]];
            earthworks_plantNo = earthworks_plantNo + count _list;
        };
    } forEach _tiles;
};
if (_done) then { earthworks_plantRound deleteAt (count earthworks_plantRound - 1) };
