/*
 * earthworks_fnc_groundPaint - draws a square piece of the original ground into a display
 * Params: [display, centre x, centre y, size in metres, heading (upwards in the picture)]
 */
params ["_d", "_cx", "_cy", "_w", ["_dir", 0]];
private _map = [_cx, _cy] call earthworks_fnc_groundMap;
private _sin = sin _dir; private _cos = cos _dir;
// world -> picture (0..1, downwards)
private _at = { params ["_px", "_py"]; private _dx = _px - _cx; private _dy = _py - _cy; [0.5 + (_dx * _cos - _dy * _sin) / _w, 0.5 - (_dx * _sin + _dy * _cos) / _w] };
private _pic = {
    params ["_file", "_mx", "_my", "_s", "_col", "_turn"];       // centre and size in the picture
    private _c = _d ctrlCreate ["earthworks_groundPic", -1];
    _c ctrlSetText _file; _c ctrlSetTextColor _col;
    _c ctrlSetPosition [_mx - _s / 2, _my - _s / 2, _s, _s]; _c ctrlCommit 0;
    if (_turn && {_dir != 0}) then { _c ctrlSetAngle [-_dir, 0.5, 0.5] };
};
// which ground lies where: samples on a grid that is the same for neighbouring pictures
private _g = if (_w > 10) then { 2 } else { 1 };
private _half = _w / 2 * (abs _sin + abs _cos) + 0.6 * _g;
private _kinds = createHashMap; private _spots = [];
for "_i" from floor ((_cx - _half) / _g) to floor ((_cx + _half) / _g) do {
    for "_j" from floor ((_cy - _half) / _g) to floor ((_cy + _half) / _g) do {
        private _p = [(_i + 0.5) * _g, (_j + 0.5) * _g]; private _tex = surfaceTexture _p;
        _kinds set [_tex, (_kinds getOrDefault [_tex, 0]) + 1];
        _spots pushBack [_tex, _p];
    };
};
private _base = ""; private _most = 0;
{ if (_y > _most) then { _base = _x; _most = _y } } forEach _kinds;
private _b = earthworks_groundBright;
private _average = {
    private _col = earthworks_groundTones get _this;
    if (isNil "_col") then { _col = ((getTextureInfo _this) param [2, [0.3, 0.27, 0.22]]) select [0, 3]; earthworks_groundTones set [_this, _col] };
    _col
};
// the ground that lies there most, as large as on the terrain
private _col = _base call _average;
["#(argb,8,8,3)color(1,1,1,1,CO)", 0.5, 0.5, 1, [_col#0 * _b, _col#1 * _b, _col#2 * _b, 1], false] call _pic;
private _tone = [_b, _b, _b, earthworks_groundGrain]; private _s = earthworks_groundPeriod / _w;
private _u0 = (_cx - _w / 2) / earthworks_groundPeriod; private _v0 = -(_cy + _w / 2) / earthworks_groundPeriod;
for "_i" from 0 to floor (1 / _s + 1) do { for "_j" from 0 to floor (1 / _s + 1) do {
    private _x0 = (_i - (_u0 - floor _u0)) * _s; private _y0 = (_j - (_v0 - floor _v0)) * _s;
    if (_x0 < 1 && {_y0 < 1}) then { [_base, _x0 + _s / 2, _y0 + _s / 2, _s, _tone, false] call _pic };
} };
// the others as soft spots of their colour
{
    _x params ["_tex", "_p"];
    if (_tex != _base) then {
        private _col = _tex call _average;
        (_p call _at) params ["_mx", "_my"];
        ["z\earthworks\addons\main\data\ground_spot_ca.paa", _mx, _my, 1.7 * _g / _w, [_col#0 * _b, _col#1 * _b, _col#2 * _b, 0.8], true] call _pic;
    };
} forEach _spots;
if (_map isNotEqualTo []) then {
    _map params ["_sat", "_k", "_px", "_py"];
    ([(0.5 - _px) / _k, (_py - 0.5) / _k] call _at) params ["_mx", "_my"];
    [_sat, _mx, _my, 1 / (_k * _w), [_b, _b, _b, earthworks_groundShare], true] call _pic;
};
// roads go on over the tiles: their picture is a square as wide as the road, repeated along it (bridges have no picture)
{
    (getRoadInfo _x) params ["", "_width", "", "_tex", "", "_mat", "_from", "_to", "_bridge"];
    if (_bridge || {_width <= 0} || {_tex == ""}) then { continue };
    // how bright it is: its material takes less light on some maps
    private _tone = earthworks_groundTones get _mat;
    if (isNil "_tone") then {
        private _cfg = loadConfig _mat; _tone = 1;
        if (isArray (_cfg >> "ambient") && {isArray (_cfg >> "diffuse")}) then { _tone = 0.3 max (((getArray (_cfg >> "ambient"))#0 + 2 * (getArray (_cfg >> "diffuse"))#0) / 3) min 1; _tone = _tone ^ 0.45 };          // (light counts linearly, a colour here does not)
        earthworks_groundTones set [_mat, _tone];
    };
    private _h = _from getDir _to;
    _from = _from vectorAdd [-0.5 * sin _h, -0.5 * cos _h, 0];      // (on older maps there is a gap between two pieces)
    private _long = (_from distance2D _to) + 0.5;
    private _n = 1 max round (_long / _width);
    private _step = _long / _n;
    for "_i" from 0 to (_n - 1) do {
        private _p = [(_from#0) + (_i + 0.5) * _step * sin _h, (_from#1) + (_i + 0.5) * _step * cos _h];
        if (_p distance2D [_cx, _cy] > 0.75 * (_w + _width)) then { continue };
        (_p call _at) params ["_mx", "_my"];
        private _c = _d ctrlCreate ["earthworks_groundPic", -1];
        _c ctrlSetText _tex; _c ctrlSetTextColor [_tone, _tone, _tone, 1];
        private _sx = _width / _w; private _sy = 1.03 * _step / _w;
        _c ctrlSetPosition [_mx - _sx / 2, _my - _sy / 2, _sx, _sy]; _c ctrlCommit 0;
        _c ctrlSetAngle [_h - _dir, 0.5, 0.5];
    };
} forEach ([_cx, _cy] nearRoads (0.75 * _w + 20));
