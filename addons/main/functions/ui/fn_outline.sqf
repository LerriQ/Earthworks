/*
 * earthworks_fnc_outline  (client)
 * Line segments [[a, b], ...] (ASL, because digging moves the ground) that outline a structure on the ground.
 * Params: [definition, origin ASL, heading, up, side, upgrades: [class, heading to add]]
 */
params ["_def", "_pos", "_dir", "_up", "_side", ["_model", ["", 0]]];
if ((_def get "type") == "upgrade") exitWith {      // a frame around the net or the sandbags
    _model params ["_class", "_turn"];
    if (_class == "") exitWith { [] };
    private _b = [_dir + _turn, _up] call earthworks_fnc_basis;
    ([_class] call earthworks_fnc_classInfo) params ["", "_min", "_max"];
    if ("_par_" in _class || {"_bank_" in _class}) then { _min set [0, 1.15] } else { if ("_net_" in _class) then { _min set [2, [0.75, 2.2] select ("vehicle" in _class)] } };
    private _c = [[_min#2 max 0.2, 0], [_max#2, 1]] apply { private _z = _x#0; [[_min#0, _min#1], [_max#0, _min#1], [_max#0, _max#1], [_min#0, _max#1]] apply { [_pos, _b, [_x#0, _x#1, _z]] call earthworks_fnc_toWorld } };
    private _l = [];
    for "_i" from 0 to 3 do { private _j = (_i + 1) mod 4; { _l pushBack _x } forEach [[_c#0#_i, _c#0#_j], [_c#1#_i, _c#1#_j], [_c#0#_i, _c#1#_i]] };
    _l
};
private _basis = [_dir, _up] call earthworks_fnc_basis;
private _lines = [];
if ((_def get "type") == "trench") then {
    private _corr = [_def get "piece", _pos, _dir, _up] call earthworks_fnc_trenchFoot;
    private _z = { [_this#0, _this#1, (_this call earthworks_fnc_origHeight) + 0.12] };
    private _shape = (earthworks_pieces get (_def get "piece")) get "outline";
    if (_shape isNotEqualTo []) then {
        private _pts = _shape apply { ([_pos, _basis, [_x#0, _x#1, 0]] call earthworks_fnc_toWorld) call _z };
        for "_i" from 1 to (count _pts - 1) do { _lines pushBack [_pts#(_i - 1), _pts#_i] };
        _corr = [];
    };
    {
        _x params ["_ax", "_ay", "_dx", "_dy", "_l2", "_h"];
        private _len = (sqrt _l2) max 0.01;
        private _ox = _dy / _len * _h; private _oy = -_dx / _len * _h;
        private _c = [[_ax + _ox, _ay + _oy], [_ax + _dx + _ox, _ay + _dy + _oy], [_ax + _dx - _ox, _ay + _dy - _oy], [_ax - _ox, _ay - _oy]];
        // skip lines that run inside another strip of the same piece
        private _others = _corr - [_x];
        {
            private _a = _x; private _b = _c select ((_forEachIndex + 1) % 4);
            private _mx = ((_a#0) + (_b#0)) / 2; private _my = ((_a#1) + (_b#1)) / 2;
            if (_others isEqualTo [] || {([_mx, _my, _others] call earthworks_fnc_corridorDist) > -0.1}) then {
                _lines pushBack [_a call _z, _b call _z];
            };
        } forEach _c;
    } forEach _corr;
} else {
    private _parts = _def get "parts";
    private _solid = _parts select { (_x#3) == 0 };
    if (_solid isEqualTo []) then { _solid = _parts };
    {
        _x params ["_class", "_offset", "_pdir"];
        _class = [_class, _side] call earthworks_fnc_partClass;
        ([_class] call earthworks_fnc_classInfo) params ["_h", "_min", "_max"];
        private _f = ((_basis#1) vectorMultiply cos _pdir) vectorAdd ((_basis#0) vectorMultiply sin _pdir);
        private _pb = [_f vectorCrossProduct _up, _f, _up];
        private _o = [_pos, _basis, _offset vectorAdd [0, 0, _h]] call earthworks_fnc_toWorld;
        private _zl = 0.03 - _h;
        private _zt = (_max#2) min (_zl + ([4, 1.2] select (_class isKindOf ["StaticWeapon", configFile >> "CfgVehicles"])));
        private _low = [[_min#0, _min#1, _zl], [_max#0, _min#1, _zl], [_max#0, _max#1, _zl], [_min#0, _max#1, _zl]] apply { [_o, _pb, _x] call earthworks_fnc_toWorld };
        private _top = [[_min#0, _min#1, _zt], [_max#0, _min#1, _zt], [_max#0, _max#1, _zt], [_min#0, _max#1, _zt]] apply { [_o, _pb, _x] call earthworks_fnc_toWorld };
        for "_i" from 0 to 3 do {
            _lines pushBack [_low select _i, _low select ((_i + 1) % 4)];
            _lines pushBack [_top select _i, _top select ((_i + 1) % 4)];
            _lines pushBack [_low select _i, _top select _i];
        };
    } forEach _solid;
};
_lines
