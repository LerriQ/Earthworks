/*
 * earthworks_fnc_hideLights  (client, once per second) - the lamps in finished hideouts and tunnels nearby
 * Lights in Arma shine through walls and ground. These are spots that hang under the roof and point down,
 * with a short reach: nothing above the room is lit.
 * The game only draws so many lights at once: the nearest ones burn, further away the glowing lamps have to do.
 * The roof stays black then, so the nearest lamps have a second light: those on a wall a point in front of it that ends after 1.3 m,
 * those under a roof a weak spot that shines up from the floor and ends between the logs and the ground.
 * No daylight comes down here, but the game does not know that: the materials of everything below the ground take little of it.
 * earthworks_lights: [hashValue of the section or node, number of the lamp, piece(, "glow")] -> light
 */
#define MOST 14
#define SECOND 8
private _cam = AGLToASL positionCameraToWorld [0, 0, 0];
private _near = [];         // [metres, key, position ASL, down, forward, kind of lamp, place on the floor below]
private _order = [];
private _add = {            // params: object, piece, pose
    params ["_obj", "_name", "_pose"];
    private _lamps = (earthworks_pieces getOrDefault [_name, createHashMap]) getOrDefault ["lamps", []];
    if (_lamps isEqualTo []) exitWith {};
    _pose params ["_pos", "_dir", "_up"];
    private _basis = [_dir, _up] call earthworks_fnc_basis;
    {
        private _p = [_pos, _basis, _x select [0, 3]] call earthworks_fnc_toWorld;
        private _d = _p vectorDistance _cam;
        if (_d < 60) then {
            _order pushBack [_d, count _near];
            // a lamp on a wall shines down and into the room, one under the roof straight down
            private _hd = _x param [4, -1];
            private _shine = _up vectorMultiply -1; private _fwd = _basis#1;
            if (_hd >= 0) then {
                private _in = ((_basis#0) vectorMultiply sin _hd) vectorAdd ((_basis#1) vectorMultiply cos _hd);
                _fwd = vectorNormalized (_in vectorAdd (_up vectorMultiply 0.55));
                _shine = vectorNormalized ((_up vectorMultiply -1) vectorAdd (_in vectorMultiply 0.55));
            };
            _near pushBack [_d, [hashValue _obj, _forEachIndex, _name], _p, _shine, _fwd, _x param [3, 0], [_pos, _basis, [_x#0, _x#1, -2.5]] call earthworks_fnc_toWorld];
        };
    } forEach _lamps;
};
{
    if (!isNull _x && {_x getVariable ["earthworks_built", false]} && {_x distance2D _cam < 70}) then {
        [_x, (earthworks_defs getOrDefault [_x getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["piece", ""], _x getVariable "earthworks_pose"] call _add;
    };
} forEach earthworks_near;
{   // junctions of tunnels have one of their own
    if (!isNull _x && {_x distance2D _cam < 62}) then { ([_x] + (_x getVariable ["earthworks_cap", ["", []]])) call _add };
} forEach earthworks_nodes;
_order sort true;
private _want = createHashMap;
private _second = SECOND;
{
    private _lamp = _near#(_x#1);
    _want set [_lamp#1, _lamp];
    if (_second > 0) then { _second = _second - 1; _want set [(_lamp#1) + ["glow"], _lamp] };
} forEach (_order select [0, MOST]);
{
    if !(_x in _want) then { deleteVehicle (earthworks_lights deleteAt _x) };
} forEach keys earthworks_lights;
{
    if !(_x in earthworks_lights) then {
        _y params ["", "", "_p", "_down", "_fwd", "_kind", "_floor"];
        // kind of lamp: 0 caged under the roof, 1 electric, 2 bright and white, 3 red, 4 caged on a wall, 5 the same in a shelter
        private _reach = [[2.2, 3.4], [3.2, 4.6], [3.2, 4.6], [2.2, 3.4], [2.2, 3.4], [2.4, 3.7]] select _kind;
        if (_kind == 5) then { _kind = 4 };
        private _colour = [[1, 0.62, 0.31], [1, 0.90, 0.72], [0.92, 1, 1], [1, 0.16, 0.08], [1, 0.62, 0.31]] select _kind;
        private _l = objNull;
        if (count _x > 3) then {
            if (_kind == 4 || {"tunnel" in (_x#2)}) then {
                _l = "#lightpoint" createVehicleLocal ASLToAGL _p;
                _l setPosASL (_p vectorAdd (_down vectorMultiply ([0.95, 0.5] select (_kind == 4))));
                _l setLightAmbient [0.6, 0.43, 0.25];
                _l setLightAttenuation ([[0, 1, 0, 1.2, 0.9, 1.5], [0, 1, 0, 1.2, 0.6, 1.3]] select (_kind == 4));
            } else {
                _l = "#lightreflector" createVehicleLocal ASLToAGL _floor;
                _l setPosASL _floor;
                _l setVectorDirAndUp [_down vectorMultiply -1, _fwd];
                _l setLightConePars [170, 130, 1];
                _l setLightAmbient [0, 0, 0];
                _l setLightAttenuation [0, 1, 0, 0.6, 2, 2.25];      // (without a quadratic part it stays dark)
            };
        } else {
            _l = "#lightreflector" createVehicleLocal ASLToAGL _p;
            _l setPosASL _p;
            _l setVectorDirAndUp [_down, _fwd];
            _l setLightAmbient ([[0.10, 0.07, 0.04], [0.10, 0.09, 0.07], [0.12, 0.13, 0.13], [0.09, 0.01, 0.01], [0.10, 0.07, 0.04]] select _kind);
            _l setLightConePars [165, 80, 1];
            // the caged ones make small pools with darkness between them, rooms where people work are lit to the corners
            _l setLightAttenuation ([0, 1, 0, 1.2] + _reach);
        };
        _l setLightColor _colour;
        _l setLightDayLight true;
        _l setLightUseFlare false;
        earthworks_lights set [_x, _l];
    };
} forEach _want;
// By day the picture is exposed for the sun, a lamp needs more to be seen: measured at 0.2 to 85000 lux, so that a tunnel always looks the same.
// Maps on which the eye gets less used to the dark (Livonia: 0.25, all others of the game 0.75) need twice as much.
private _slow = getNumber (configFile >> "CfgWorlds" >> worldName >> "HDRNewPars" >> "eyeAdaptFactorDark");
([[180, 2.47], [650, 4.9]] select (_slow > 0 && _slow < 0.5)) params ["_night", "_day"];
private _light = _night + _day * (0 max (getLighting#1)) ^ 0.83;
{
    // (the second light of a lamp is weaker: in front of a wall, below a roof)
    private _kind = (_want getOrDefault [_x, [0, 0, 0, 0, 0, 4]])#5;
    private _part = if (count _x == 3) then { [1, 1.2] select (_kind == 5) } else { if (_kind > 3 || {"tunnel" in (_x#2)}) then { 0.42 } else { 0.35 } };
    _y setLightIntensity (_light * _part);
} forEach earthworks_lights;
