/*
 * earthworks_fnc_aiGraph  (every machine, only when somebody needs a way)
 * Net of points along the walking lines (path[]) of all dug sections, hubs and ramps. Kept until
 * something is dug or filled in. A line that ends on ground level is a way out.
 * Returns: [points ASL, neighbours per point [[index, metres], ...], ways out (indices), points under a roof, time,
 *          [[section, first, last point], ...]]
 */
if (earthworks_aiGraph isNotEqualTo [] && {time - (earthworks_aiGraph#4) < 30}) exitWith { earthworks_aiGraph };
private _pos = []; private _adj = []; private _exits = []; private _roofed = []; private _parts = [];
private _join = {
    params ["_a", "_b"];
    private _l = (_pos#_a) distance2D (_pos#_b);
    (_adj#_a) pushBack [_b, _l]; (_adj#_b) pushBack [_a, _l];
};
// points every 1.6 m from an existing point to a place, returns the index of the last one
private _line = {
    params ["_a", "_to"];
    private _from = _pos#_a;
    private _n = 1 max ceil ((_from distance2D _to) / 1.6);
    for "_i" from 1 to _n do {
        private _b = _pos pushBack (vectorLinearConversion [0, _n, _i, _from, _to]);
        _adj pushBack [];
        [_a, _b] call _join;
        _a = _b;
    };
    _a
};
// the lines of one model, returns their corners as [[x, y, z of the model], index]
private _add = {
    params ["_name", "_pose"];
    _pose params ["_o", "_dir", "_up"];
    private _piece = earthworks_pieces get _name;
    private _b = [_dir, _up] call earthworks_fnc_basis;
    private _first = count _pos;
    private _known = [];
    {
        private _corners = _x; private _a = -1;
        {
            private _m = _x;
            private _i = _known findIf { (_x#0) vectorDistance _m < 0.2 };
            private _p = -1;
            if (_i >= 0) then {
                _p = (_known#_i)#1;
                if (_a >= 0) then { [_a, _p] call _join };
            } else {
                private _w = [_o, _b, _m vectorAdd [0, 0, 0.05]] call earthworks_fnc_toWorld;
                if (_a >= 0) then { _p = [_a, _w] call _line } else { _p = _pos pushBack _w; _adj pushBack [] };
                _known pushBack [_m, _p];
            };
            if ((_m#2) > -0.2 && {_forEachIndex in [0, count _corners - 1]}) then { _exits pushBackUnique _p };
            _a = _p;
        } forEach _corners;
    } forEach (_piece get "path");
    if (_piece get "roofed") then {
        for "_i" from _first to (count _pos - 1) do { _roofed pushBack _i };
    } else {
        if ((_piece get "rooms") isNotEqualTo []) then {
            private _rooms = [[_o, _b#1, _up], _piece get "rooms"] call earthworks_fnc_worldCorridors;
            for "_i" from _first to (count _pos - 1) do {
                if (([(_pos#_i)#0, (_pos#_i)#1, _rooms] call earthworks_fnc_corridorDist) < 0) then { _roofed pushBack _i };
            };
        };
    };
    _known
};
private _nodes = createHashMap;     // node -> corners of the hub, ramp or end wall there
{
    (_x getVariable ["earthworks_cap", ["", []]]) params ["_kind", "_pose"];
    if (_kind != "") then { _nodes set [hashValue _x, [_kind, _pose] call _add] };
} forEach (earthworks_nodes select { !isNull _x });
{
    private _links = _x getVariable ["earthworks_links", -1];
    private _name = (earthworks_defs getOrDefault [_x getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["piece", ""];
    if (_links isEqualType [] && {!isNull ((_x getVariable ["earthworks_parts", []]) param [0, objNull])}
        // nobody walks into a hideout before it is finished
        && {((earthworks_pieces get _name) get "rooms") isEqualTo [] || {_x getVariable ["earthworks_built", false]}}) then {
        private _begin = count _pos;
        private _known = [_name, _x getVariable "earthworks_pose"] call _add;
        _parts pushBack [_x, _begin, count _pos - 1];
        {
            private _theirs = if (isNull (_links#_forEachIndex)) then { [] } else { _nodes getOrDefault [hashValue (_links#_forEachIndex), []] };
            private _m = [_x#0, _x#1, 0];
            private _i = _known findIf { (_x#0) distance2D _m < 0.5 };
            // hubs and caps have their first corner where the section arrives
            if (_i >= 0 && {_theirs isNotEqualTo []}) then { [(_known#_i)#1, (_theirs#0)#1] call _join };
        } forEach ((earthworks_pieces get _name) get "ends");
    };
} forEach (earthworks_sites select { !isNull _x });
earthworks_aiGraph = [_pos, _adj, _exits, _roofed, time, _parts];
earthworks_aiDists = createHashMap; earthworks_aiSpots = [];
earthworks_aiGraph
