/*
 * earthworks_fnc_aiPath  (every machine)
 * Turns a way with corners into a line that a man can walk: the corners are round, but stay inside the lane.
 * Params: [points ASL (the first one is where he stands), at most this many metres]
 * Returns: [points about 0.3 m apart: [position, metres a second a man can turn with there, metres to the end of the whole way], ...],
 *          index of the first point of the way that is not part of the line (-1 = all are)
 */
params ["_pts", ["_max", 14]];
// corners only: the net has a point every 1.6 m on straight lines as well
private _c = [_pts#0]; private _from = [0];
for "_i" from 1 to (count _pts - 2) do {
    private _a = _c select -1; private _b = _pts#_i; private _d = _pts#(_i + 1);
    private _l1 = _a distance2D _b; private _l2 = _b distance2D _d;
    if (_l1 < 0.2 || {_l2 < 0.05}) then { continue };
    private _cos = (((_b#0) - (_a#0)) * ((_d#0) - (_b#0)) + ((_b#1) - (_a#1)) * ((_d#1) - (_b#1))) / (_l1 * _l2);
    if (_cos > 0.9962 && {abs (((_b#2) - (_a#2)) / _l1 - ((_d#2) - (_b#2)) / _l2) < 0.15}) then { continue };
    _c pushBack _b; _from pushBack _i;
};
_c pushBack (_pts select -1); _from pushBack (count _pts - 1);
private _n = count _c - 1;
private _line = [];
private _len = 0;
private _next = -1;
private _start = _c#0;
private _put = {        // straight on to there, a point every 0.3 m
    params ["_to"];
    private _l = _start distance2D _to;
    private _k = 1 max ceil (_l / 0.3);
    for "_j" from 1 to _k do {
        private _p = vectorLinearConversion [0, _k, _j, _start, _to];
        _line pushBack [_p, 9, 0];
    };
    _len = _len + _l;
    _start = _to;
};
for "_i" from 1 to (_n - 1) do {
    private _a = _c#(_i - 1); private _b = _c#_i; private _d = _c#(_i + 1);
    private _l1 = _a distance2D _b; private _l2 = _b distance2D _d;
    private _turn = acos (-1 max (1 min ((((_b#0) - (_a#0)) * ((_d#0) - (_b#0)) + ((_b#1) - (_a#1)) * ((_d#1) - (_b#1))) / (_l1 * _l2))));
    private _half = sin (_turn / 2);
    // how far from the corner the curve begins: it passes 0.25 m beside the corner, 0.32 m when it is a sharp one
    private _t = 1.4 min (0.48 * _l1) min (0.48 * _l2) min (2 * ([0.25, 0.32] select (_turn > 75)) / (_half max 0.05));
    private _p0 = _b vectorAdd ((_a vectorDiff _b) vectorMultiply (_t / _l1));
    private _p2 = _b vectorAdd ((_d vectorDiff _b) vectorMultiply (_t / _l2));
    [_p0] call _put;
    private _k = 2 max ceil (2 * _t / 0.3);
    for "_j" from 1 to _k do {
        private _s = _j / _k;
        private _p = ((_p0 vectorMultiply ((1 - _s) ^ 2)) vectorAdd (_b vectorMultiply (2 * _s * (1 - _s)))) vectorAdd (_p2 vectorMultiply (_s ^ 2));
        _line pushBack [_p, 9, 0];
    };
    _len = _len + 1.9 * _t;
    _start = _p2;
    if (_len > _max) exitWith { _next = _from#(_i + 1) };
};
if (_next < 0) then { [_c#_n] call _put };
// how fast he can go round the curves: not more than 150 degrees a second, looked at over 1.2 m
private _dirs = [];
{ private _a = (_line#((_forEachIndex - 1) max 0))#0; private _b = (_line#((_forEachIndex + 1) min (count _line - 1)))#0; _dirs pushBack (((_b#0) - (_a#0)) atan2 ((_b#1) - (_a#1))) } forEach _line;
{
    private _turn = abs ((((_dirs#((_forEachIndex + 2) min (count _line - 1))) - (_dirs#((_forEachIndex - 2) max 0)) + 540) mod 360) - 180);
    _x set [1, 9 min (180 / (_turn max 1))];
} forEach _line;
// metres that are left from each point
private _rest = 0;
if (_next >= 0) then {
    private _q = _start;
    for "_i" from _next to (count _pts - 1) do { _rest = _rest + ((_pts#_i) distance2D _q); _q = _pts#_i };
};
for "_i" from (count _line - 1) to 0 step -1 do {
    if (_i < count _line - 1) then { _rest = _rest + ((_line#_i#0) distance2D (_line#(_i + 1)#0)) };
    (_line#_i) set [2, _rest];
};
[_line, _next]
