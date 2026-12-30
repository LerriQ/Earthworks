/*
 * earthworks_fnc_deployPlaces  (server) - free places to arrive at, one man each. Whoever gets one has it to himself for some
 * seconds: people who come at the same moment do not end up in each other.
 * In a hideout: arrive[] of its piece ({x, y, heading}), then places[], then points of the line along which people walk.
 * At a Deployment Point: the ground in front of the board, then all around it.
 * Params: [hideout or Deployment Point, how many, places some of them should get if they are free: [position, heading] or []]
 * Returns: [[position ASL, heading], ...], fewer when it is crowded
 */
params ["_to", "_count", ["_wish", []]];
private _tiers = [];        // lists of [position ASL, heading], the good ones first
if (_to in earthworks_signs) then {
    private _base = getPosWorld _to; private _front = getDir _to + 180;
    private _foot = (getPosASL _to)#2;
    private _eye = _base vectorAdd [0.6 * sin _front, 0.6 * cos _front, 0];
    _eye set [2, _foot + 1.1];
    private _near = []; private _round = []; private _close = []; private _tight = []; private _behind = [];
    {
        private _r = _x; private _step = 60 / _r * 1.2;
        for "_i" from 0 to floor (180 / _step) do {
            {
                private _a = _x;
                private _p = [(_base#0) + _r * sin (_front + _a), (_base#1) + _r * cos (_front + _a), _foot];
                private _floor = [_p vectorAdd [0, 0, 1.1], 2.6, _to] call earthworks_fnc_floorBelow;
                if (_floor isEqualTo []) then { continue };
                _p set [2, (_floor#0) + 0.03];
                if (surfaceIsWater _p && {(_p#2) < 0}) then { continue };
                private _here = [_p, _front + _a]; private _ahead = abs _a < 80;
                if (lineIntersectsSurfaces [_eye, _p vectorAdd [0, 0, 1.1], _to, objNull, true, 1, "GEOM", "VIEW"] isNotEqualTo []) then {
                    if (_r < 3 && _ahead) then { _behind pushBack _here };         // a wall between him and the board
                    continue
                };
                private _free = {       // nothing where he will stand
                    [[0.35, 0.35], [-0.35, 0.35], [0.35, -0.35], [-0.35, -0.35]] findIf {
                        lineIntersectsSurfaces [_p vectorAdd [_x#0, _x#1, 0.4], _p vectorAdd [-(_x#0), -(_x#1), 1.75], _to, objNull, true, 1, "GEOM", "NONE"] isNotEqualTo []
                    } < 0
                };
                if (call _free) then { (if (_r < 1.5) then { _close } else { [_round, _near] select _ahead }) pushBack _here } else { if (_r < 3 && _ahead) then { _tight pushBack _here } };
            } forEach ([[_i * _step, -_i * _step], [0]] select (_i == 0));
        };
    } forEach [1.9, 3.1, 4.3, 5.5, 1.2];
    _tiers = [_near, _round, _close, _tight + _behind];
    if (_tiers isEqualTo [[], [], [], []]) then {       // it hangs in the air: below it
        private _p = _to getPos [1.9, _front];
        private _floor = [[_p#0, _p#1, _foot + 1], 60, _to] call earthworks_fnc_floorBelow;
        if (_floor isNotEqualTo []) then { _tiers set [3, [[[_p#0, _p#1, (_floor#0) + 0.03], _front]]] };
    };
} else {
    private _def = earthworks_defs get (_to getVariable "earthworks_def");
    private _piece = earthworks_pieces getOrDefault [_def get "piece", createHashMap];
    (_to getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
    private _basis = [_dir, _up] call earthworks_fnc_basis;
    private _deep = -(_piece getOrDefault ["depth", 0]);
    private _put = {        // [x, y, z of the floor there, heading] in model space
        params ["_px", "_py", "_pz", "_turn"];
        private _p = [_pos, _basis, [_px, _py, _pz + 0.9]] call earthworks_fnc_toWorld;
        private _floor = [_p, 1.6] call earthworks_fnc_floorBelow;
        if (_floor isNotEqualTo []) then { [[_p#0, _p#1, (_floor#0) + 0.03], _dir + _turn] } else { [] }
    };
    private _good = (_piece getOrDefault ["arrive", []]) apply { [_x#0, _x#1, _deep, _x param [2, 0]] };
    private _more = (_piece getOrDefault ["places", []]) apply { [_x#0, _x#1, _x param [3, _deep]] };
    // without arrive[]: towards the middle of the room
    private _mid = [0, 0]; private _of = [_more, _good] select (_good isNotEqualTo []);
    { _mid = [(_mid#0) + (_x#0) / count _of, (_mid#1) + (_x#1) / count _of] } forEach _of;
    { _x pushBack (_x getDir _mid) } forEach _more;
    private _line = []; private _stairs = [];
    {
        for "_i" from (count _x - 1) to 1 step -1 do {
            private _a = _x#_i; private _b = _x#(_i - 1); private _l = _a vectorDistance _b;
            for "_s" from 0 to _l step 0.35 do {
                private _p = _a vectorAdd ((_b vectorDiff _a) vectorMultiply (_s / (_l max 0.01)));
                private _at = [_p#0, _p#1, _p#2, _p getDir _mid];
                if ((_p#2) < _deep + 0.1) then { _line pushBack _at } else { if ((_p#2) < _deep * 0.6) then { _stairs pushBack _at } };
            };
        };
    } forEach (_piece getOrDefault ["path", []]);
    if (_good isEqualTo [] && {_line isEqualTo []} && {_more isEqualTo []}) then {      // a structure without a room: around it
        private _r = (_to getVariable ["earthworks_radius", 2]) + 1;
        for "_a" from 0 to 330 step 30 do { _more pushBack [_r * sin _a, _r * cos _a, 0, _a] };
    };
    _tiers = [_good, _more, _line, _stairs] apply { (_x apply { _x call _put }) - [[]] };
};
// who stands there already, or is about to
earthworks_deployHeld = earthworks_deployHeld select { (_x#1) > time };
private _taken = (allUnits select { alive _x && {isNull objectParent _x} && {_x distance2D _to < 25} }) apply { getPosASL _x };
_taken append (earthworks_deployHeld apply { _x#0 });
private _free = { params ["_p", "_gap"]; _taken findIf { _x distance2D _p < _gap && {abs ((_x#2) - (_p#2)) < 1.6} } < 0 };
private _out = [];
for "_i" from 0 to (_count - 1) do {
    private _w = _wish param [_i, []];
    if (_w isNotEqualTo [] && {!([_w#0, 0.68] call _free)}) then { _w = [] };
    if (_w isNotEqualTo []) then { _taken pushBack (_w#0) };
    _out pushBack _w;
};
{
    _x params ["_gap", "_which"];
    {
        {
            private _i = _out find [];
            if (_i < 0) exitWith {};
            if ([_x#0, _gap] call _free) then { _out set [_i, _x]; _taken pushBack (_x#0) };
        } forEach (_tiers param [_x, []]);
    } forEach _which;
} forEach [[0.95, [0]], [0.75, [0]], [0.95, [1, 2]], [0.68, [0, 1, 2, 3]]];          // [metres to the next man, lists]
_out = _out - [[]];
{ earthworks_deployHeld pushBack [_x#0, time + 6] } forEach _out;
_out
