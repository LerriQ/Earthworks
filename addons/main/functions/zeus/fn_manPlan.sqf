/*
 * earthworks_fnc_manPlan - who stands where when soldiers man a trench? Only calculates, nobody moves
 * Places are taken from the given point outwards, on the side of the trench that looks the wanted way. If they
 * do not suffice, the men move closer together, then the flanks and a second line are used, then the next trench.
 * Params: [soldiers, position, heading (-1 = all round), metres between two men, how far away a trench may be,
 *         tunnels and hideouts: 0 = nobody, 1 = every third man (more if the trenches are full), 2 = everybody (default: 1)]
 * Returns: [[soldier, position ASL, heading], ...]   Who is missing in there found no place
 */
params ["_units", "_at", "_dir", "_space", "_radius", ["_under", 1]];
private _want = count _units;
if (_want == 0) exitWith { [] };
// where others stand, or will stand
private _others = (allUnits - _units) select { alive _x && {isNull objectParent _x} && {_x distance2D _at < _radius + 200} } apply { (_x getVariable ["earthworks_post", [getPosASL _x]])#0 };
private _guns = (ASLToAGL [_at#0, _at#1, 0]) nearEntities ["StaticWeapon", _radius + 100];
private _taken = [];
private _systems = [_at, _radius] call earthworks_fnc_manSystems;
// below the ground: nearest system first, no matter which way they look
private _low = [];
if (_under > 0) then {
    { private _k = _forEachIndex; { _low pushBack [_k, round ((_x#0) distance2D _at), count _low, _x#0, _x#1] } forEach ([_x] call earthworks_fnc_manRooms) } forEach _systems;
    _low sort true;
};
private _below = {      // so many men in all
    params ["_upTo"];
    private _s = _space max 1.2;
    while { _s > 0 && {count _taken < _upTo} } do {
        {
            if (count _taken >= _upTo) exitWith {};
            private _p = _x#3;
            if (_taken findIf { (_x#0) distance2D _p < _s } < 0 && {_others findIf { _x distance2D _p < _s } < 0}) then { _taken pushBack [_p, _x#4] };
        } forEach _low;
        _s = if (_s > 1.21) then { 1.2 max (0.7 * _s) } else { 0 };
    };
};
[[0, ceil (_want / 3), _want] select _under] call _below;
{
    private _views = createHashMap;     // section and side -> is there another trench in front of it?
    private _spots = [];
    {
        _x params ["_p", "_h", "_root"];
        private _off = if (_dir < 0) then { 0 } else { abs (((_h - _dir + 540) mod 360) - 180) };
        if (_off > 95 || {_guns findIf { _x distance2D _p < 1.3 } >= 0}) then { continue };
        private _look = if (_dir < 0) then { _h } else { _h + (-35 max (35 min (((_dir - _h + 540) mod 360) - 180))) };
        private _behind = _views getOrDefaultCall [[hashValue _root, round _h], {
            ([_p, _p vectorAdd [28 * sin _look, 28 * cos _look, 0], 28, true] call earthworks_fnc_aiAhead) >= 0
        }, true];
        _spots pushBack [([0, 1, 3] select (parseNumber (_off > 46) + parseNumber (_off > 68))) + ([0, 2] select _behind), round (_p distance2D _at), _forEachIndex, _p, (_look + 360) mod 360, _root getVariable ["earthworks_def", ""] == "TrenchFoxhole"];
    } forEach ([_x] call earthworks_fnc_manSpots);
    _spots sort true;
    {
        private _ranks = _x; private _s = _space max 1.4;
        while { _s > 0 && {count _taken < _want} } do {
            {
                if (count _taken >= _want) exitWith {};
                _x params ["_rank", "", "", "_p", "_look", "_hole"];
                if (_rank in _ranks && {_hole || {_s > 1}} && {_taken findIf { (_x#0) distance2D _p < _s } < 0} && {_others findIf { _x distance2D _p < _s } < 0}) then {
                    _taken pushBack [_p, _look];
                };
            } forEach _spots;
            // shoulder to shoulder at the closest, and two men in a foxhole
            _s = if (_s > 1.41) then { 1.4 max (0.7 * _s) } else { [0, 0.85] select (_s > 1) };
        };
    } forEach [[0, 1], [2, 3], [4, 5]];
    if (count _taken >= _want) exitWith {};
} forEach ([_systems, []] select (_under == 2));
if (_under == 1) then { [_want] call _below };
if (_taken isEqualTo []) exitWith { [] };

// everybody goes to the place that is nearest along the line, groups stay together: no ways cross
private _mid = [0, 0, 0]; { _mid = _mid vectorAdd (_x#0) } forEach _taken; _mid = _mid vectorMultiply (1 / count _taken);
private _along = if (_dir < 0) then { { _mid getDir _this } } else { { (_this#0) * cos _dir - (_this#1) * sin _dir } };
private _n = -1;
private _places = _taken apply { _n = _n + 1; [(_x#0) call _along, _n] };
_places sort true;
private _groups = [];
{ _groups pushBackUnique group _x } forEach _units;
_n = -1;
private _order = _groups apply {
    _n = _n + 1;
    private _men = (units _x) arrayIntersect _units; private _k = -1;
    _men = _men apply { _k = _k + 1; [(getPosASL _x) call _along, _k, _x] };
    private _sum = 0; { _sum = _sum + (_x#0) } forEach _men;
    _men sort true;
    [_sum / count _men, _n, _men apply { _x#2 }]
};
_order sort true;
private _men = [];
{ _men append (_x#2) } forEach _order;
// nobody without a place in the middle of a group if there are too few: the last ones of the list stay
_n = -1;
_places apply { _n = _n + 1; private _t = _taken#(_x#1); [_men#_n, _t#0, _t#1] }