/*
 * earthworks_fnc_groundMap - where the satellite picture of a place is, read from the terrain's own materials
 * Params: [x, y]   Returns: [texture, k, px, py]: u = k * x + px, v = py - k * y.  [] = this terrain has none
 * The first call also sets earthworks_groundPeriod (metres per repeat of a ground texture), earthworks_groundLight (which of our
 * materials takes the light as the terrain does) and earthworks_groundBright.
 */
params ["_x0", "_y0"];
if (isNil "earthworks_groundSegs") then {
    earthworks_groundSegs = createHashMap;
    earthworks_groundPeriod = 4; earthworks_groundLight = 0; earthworks_groundBright = 0.98; earthworks_groundStep = 0; earthworks_groundFiles = [];
    private _path = getText (configFile >> "CfgWorlds" >> worldName >> "worldName") splitString "\";
    private _dir = (_path select [0, (count _path - 1) max 0]) joinString "\";
    {
        earthworks_groundFiles = (addonFiles [_dir + _x, ".rvmat"]) select { "\layers\p_" in toLowerANSI _x };
        if (earthworks_groundFiles isNotEqualTo []) exitWith {};
    } forEach ["\data\layers\", "\data\", "\"];
    {
        private _cfg = loadConfig _x;
        private _uv = _cfg >> "TexGen3" >> "uvTransform";
        private _k = (getArray (_uv >> "aside")) param [0, 0];
        (((_x splitString "\") select -1) splitString "_") params ["", ["_no", ""]];
        (_no splitString "-") params [["_a", ""], ["_b", ""]];
        if (_k > 0 && {_a != ""} && {_b != ""}) then {
            // neighbouring pictures overlap a little: the share of a picture that is its own, from both directions
            (getArray (_uv >> "pos")) params ["_px", "_py"];
            private _s1 = (0.5 - _px) / (parseNumber _a + 0.5);
            private _s2 = (0.5 - _py + _k * worldSize) / (parseNumber _b + 0.5);
            if (abs (_s1 - _s2) < 0.002 && {_s1 > 0.5} && {_s1 < 1.001}) then {
                earthworks_groundStep = _s1 / _k;
                private _rep = (getArray (_cfg >> "TexGen2" >> "uvTransform" >> "aside")) param [0, 0];
                if (_rep > 0) then { earthworks_groundPeriod = 2 max ((getTerrainInfo#0) / _rep) min 20 };
                private _am = (getArray (_cfg >> "ambient")) param [0, 1]; private _di = (getArray (_cfg >> "diffuse")) param [0, 1];
                if (_di > 0 && {_am / _di > 1.8}) then { earthworks_groundLight = 1; earthworks_groundBright = 0.97 * (_am + _di) / 2 } else { earthworks_groundBright = 0.98 * (0.5 max ((_am + 2 * _di) / 3) min 1.2) };
            };
        };
        if (earthworks_groundStep > 0) exitWith {};
    } forEach (earthworks_groundFiles select [0, 60]);
};
if (earthworks_groundStep <= 0) exitWith { [] };
private _key = [floor (_x0 / earthworks_groundStep), floor ((worldSize - _y0) / earthworks_groundStep)];
private _seg = earthworks_groundSegs get _key;
if (isNil "_seg") then {
    _seg = [];
    private _three = { private _s = str _this; while { count _s < 3 } do { _s = "0" + _s }; _s };
    private _name = "\p_" + (_key#0 call _three) + "-" + (_key#1 call _three);
    private _i = earthworks_groundFiles findIf { _name in toLowerANSI _x };
    if (_i >= 0) then {
        private _cfg = loadConfig (earthworks_groundFiles#_i);
        private _uv = _cfg >> "TexGen3" >> "uvTransform";
        (getArray (_uv >> "pos")) params [["_px", 0], ["_py", 0]];
        _seg = [getText (_cfg >> "Stage0" >> "texture"), (getArray (_uv >> "aside")) param [0, 0], _px, _py];
        if (_seg#0 == "" || {_seg#1 <= 0}) then { _seg = [] };
    };
    earthworks_groundSegs set [_key, _seg];
};
if (_seg isEqualTo []) exitWith { [] };
_seg params ["", "_k", "_px", "_py"];
private _u = _k * _x0 + _px; private _v = _py - _k * _y0;
if (_u < 0 || {_u > 1} || {_v < 0} || {_v > 1}) exitWith { [] };
_seg
