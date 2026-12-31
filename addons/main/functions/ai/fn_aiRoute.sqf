/*
 * earthworks_fnc_aiRoute  (every machine)
 * A way into, along or out of the trenches. Ramps are preferred, soldiers beside a trench jump in.
 * Params: [from ASL, to, starts inside?, ends inside?, metres to stop short, unit, follows somebody? (then it ends where that
 *         one is, in the lane)]
 * Returns: points to walk through, [] = none
 */
params ["_from", "_to", "_in", "_toIn", "_gap", "_unit", ["_follow", false]];
(call earthworks_fnc_aiGraph) params ["_pos", "_adj", "_exits", "_roofed"];
if (_pos isEqualTo []) exitWith { [] };
_to = [_to#0, _to#1, 0];
// in a room he stays on the free floor: at most 0.9 m from the walking line, beds and boxes are in the way
private _floor = {
    params ["_i", "_z"];
    private _q = [_to#0, _to#1, _z];
    if (_i in _roofed) then {
        private _c = _pos#_i; private _d = _c distance2D _to;
        if (_d > 0.9) then { _q = _c vectorAdd (([_to#0 - _c#0, _to#1 - _c#1, 0]) vectorMultiply (0.9 / _d)) };
    };
    _q
};
private _nearest = { private _q = _this; private _ds = _pos apply { _x distance2D _q }; private _m = selectMin _ds; [_ds find _m, _m] };

private _src = ([_to, _from] select _in) call _nearest;
if (_src#1 > 3) exitWith { [] };
_src = _src#0;
// from one place in the trenches to another: from the goal, so that a squad on the way to its leader shares one search
private _end = -1;
if (_in && _toIn) then {
    _end = (_to call _nearest)#0;
    if (((_end call earthworks_fnc_aiDist)#0#_src) > 1e8) then { _end = -1 };
};
private _between = _end >= 0;
([_src, _end] select _between call earthworks_fnc_aiDist) params ["_dist", "_prev"];
private _chain = { private _r = []; private _i = _this; while { _i >= 0 } do { _r pushBack (_pos#_i); _i = _prev#_i }; _r };

private _way = [];
if (_in) then {
    if (_between) then {
        _way = _src call _chain;
        _way pushBack ([_end, (_pos#_end)#2] call _floor);
    } else {
        _gap = 0;           // out, all the way
        // points he can reach, best first
        private _rank = { private _r = []; { if ((_dist#_x) < 1e8) then { _r pushBack [(_dist#_x) + ((_pos#_x) distance2D _to), _x] } } forEach _this; _r sort true; (_r select [0, 12]) apply { _x#1 } };
        private _clear = {      // the first of them from which the straight way on is free, -1 = none
            private _i = _this findIf { ([_pos#_x, _to, 30, true] call earthworks_fnc_aiAhead) < 0 };
            if (_i < 0) then { -1 } else { _this#_i }
        };
        private _ways = _exits call _rank;
        _end = _ways call _clear;
        private _over = _end < 0;
        if (_over) then {
            // from no ramp a free way leads on, or there is none (closed ring): to an open place near his goal, there over the edge
            private _all = []; { if !(_forEachIndex in _roofed) then { _all pushBack _forEachIndex } } forEach _pos;
            _all = _all call _rank;
            _end = _all call _clear;
            if (_end < 0) then { _over = _ways isEqualTo []; _end = (if (_over) then { _all } else { _ways }) param [0, -1] };
        };
        if (_end >= 0) then { _way = _end call _chain; reverse _way };
        if (_over && {_end < 0 || {_from distance2D (_pos#_end) < 1.2}}) then { [_unit, _to] call earthworks_fnc_aiClimb; _way = [] };
    };
    // do not turn back to a point that is already behind him
    if (count _way > 1 && {_from distance2D (_way#1) <= (_way#0) distance2D (_way#1)}) then { _way deleteAt 0 };
} else {
    // [cost, point, ramp?]
    private _try = [];
    { if ((_dist#_x) < 1e8) then { _try pushBack [(_dist#_x) + ((_pos#_x) distance2D _from), _x, true] } } forEach _exits;
    private _reach = [12, 45] select (_try isEqualTo []);        // (no ramp anywhere: over the edge, also when he is above a tunnel further on)
    { private _d = _x distance2D _from; if (_d < _reach && {(_dist#_forEachIndex) < 1e8} && {!(_forEachIndex in _roofed)}) then { _try pushBack [(_dist#_forEachIndex) + _d + 8, _forEachIndex, false] } } forEach _pos;
    _try sort true;
    private _c = earthworks_cellSize;
    private _free = {
        _x params ["", "_n", "_ramp"];
        private _e = _pos#_n;
        private _ok = true;
        // Over the roof of a hideout or tunnel and in right beside it: he would turn round while he is still up there, and follow
        // his way on top of the room. So he goes in a bit further out
        if (_far && !_ramp && {([_e#0, _e#1, (earthworks_cells getOrDefault [[floor (_e#0 / _c), floor (_e#1 / _c)], []]) param [3, []]] call earthworks_fnc_corridorDist) < 1.4}) then {
            private _k = ceil ((_from distance2D _e) / 0.6);
            for "_j" from 0 to _k do {
                private _s = vectorLinearConversion [0, _k max 1, _j, _from, _e];
                if (([_s#0, _s#1, (earthworks_cells getOrDefault [[floor (_s#0 / _c), floor (_s#1 / _c)], []]) param [3, []]] call earthworks_fnc_corridorDist) < 0) exitWith { _ok = false };
            };
        };
        if (_ok && {_ramp || _strict}) then {    // the way there must not lead across another trench
            private _k = ceil ((_from distance2D _e) / 0.8);
            for "_j" from 0 to _k do {
                private _s = vectorLinearConversion [0, _k max 1, _j, _from, _e];
                private _cl = earthworks_cells getOrDefault [[floor (_s#0 / _c), floor (_s#1 / _c)], []];
                if (_cl isNotEqualTo [] && {_ramp || {_s distance2D _e > 1.8}}
                    && {([_s#0, _s#1, _cl#2] call earthworks_fnc_corridorDist) < 0.2}) exitWith { _ok = false };
            };
        };
        _ok && {(lineIntersectsSurfaces [_from vectorAdd [0, 0, 1], [_e#0, _e#1, (_e call earthworks_fnc_origHeight) + 1], _unit, objNull, true, 4, "GEOM", "NONE"]) findIf {
            private _o = _x#2;
            !isNull _o && {!(_o isKindOf "CAManBase")} && {!(_o isKindOf "earthworks_model_base")} && {!(isSimpleObject _o && {"earthworks" in toLowerANSI ((getModelInfo _o)#1)})}
        } < 0}
    };
    private _strict = true; private _far = true;
    private _i = (_try select [0, 12]) findIf _free;
    if (_i < 0) then { _strict = false; _i = (_try select [0, 8]) findIf _free };
    if (_i < 0) then { _far = false; _i = (_try select [0, 8]) findIf _free };
    if (_i >= 0) then {
        _way = (_try#_i#1) call _chain;
        // the men behind the leader come inside as well
        _gap = _gap min (0 max ((_dist#(_try#_i#1)) - ([1, 7.2] select (_try#_i#2))));
        _way pushBack ([_src, (_pos#_src)#2] call _floor);
    };
};
// stop short of the man in front
private _shorten = { while { _gap > 0 && {count _way > 0} } do {
    private _last = _way deleteAt (count _way - 1);
    private _before = if (_way isEqualTo []) then { _from } else { _way select -1 };
    private _l = _last distance2D _before;
    if (_l > _gap) then { _way pushBack (_last vectorAdd ((_before vectorDiff _last) vectorMultiply (_gap / _l))); _gap = 0 } else { _gap = _gap - _l };
} };
private _follows = _gap > 0;
call _shorten;
// and not where somebody else stands or is about to stand
if (_follows) then {
    for "_i" from 1 to 5 do {
        if (count _way < ([2, 1] select _in)) exitWith {};
        private _end = _way select -1;
        if (((ASLToAGL _end) nearEntities ["CAManBase", 1.1]) findIf { _x != _unit && {alive _x} } < 0
            && {earthworks_aiLed findIf { (_x#0) != _unit && {((_x#1) select -1) distance2D _end < 1.1} } < 0}) exitWith {};
        _gap = 1.2;
        call _shorten;
    };
};
// He ends up on the firing step, where he can shoot over the edge and leaves the lane free
if (_toIn && !_follow && {_way isNotEqualTo []}) then {
    private _end = _way select -1;
    private _before = if (count _way > 1) then { _way select -2 } else { _from };
    private _v = _before vectorFromTo [_end#0, _end#1, _before#2];
    private _ec = earthworks_cells getOrDefault [[floor ((_end#0) / earthworks_cellSize), floor ((_end#1) / earthworks_cellSize)], [[], 0, []]];
    // (whoever was sent to a place beside the lane already is on the step)
    if (vectorMagnitude _v > 0.5 && {!((_end call _nearest)#0 in _roofed)} && {([_end#0, _end#1, _ec#2] call earthworks_fnc_corridorDist) < -0.6}) then {
        private _side = [_v#1, -(_v#0), 0];
        // towards the enemy if he knows one
        private _foe = _unit findNearestEnemy _unit;
        if (!isNull _foe && {((_unit getDir _foe) - ((_side#0) atan2 (_side#1))) call { cos _this < 0 }}) then { _side = _side vectorMultiply -1 };
        private _step = _end vectorAdd (_side vectorMultiply 0.8);
        private _cl = earthworks_cells getOrDefault [[floor ((_step#0) / earthworks_cellSize), floor ((_step#1) / earthworks_cellSize)], [[], 0, []]];
        if (([_step#0, _step#1, _cl#2] call earthworks_fnc_corridorDist) < -0.15) then { _way set [count _way - 1, _step] };
    };
};
_way
