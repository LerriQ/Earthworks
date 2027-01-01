/*
 * earthworks_fnc_trenchCheck
 * Can a trench piece be dug here? Returns "" or the reason why not.
 * Params: [piece name, origin ASL, heading, up, ends (see earthworks_fnc_trenchSpan), max slope, ignored objects,
 *          nodes that will be joined at the same time: their ways out are not needed any more]
 *         an end with the heading -1 only names the node the piece belongs to (ramps)
 */
params ["_name", "_pos", "_dir", "_up", "_ends", "_maxSlope", ["_ignore", []], ["_joins", []]];
if ((_up#2) < cos _maxSlope) exitWith { format ["Too steep: %1 degrees, %2 at most", ceil acos (_up#2), _maxSlope] };
private _piece = earthworks_pieces get _name;
if (_ends isEqualTo [] && {(_piece get "connectors") isNotEqualTo []}) exitWith {
    ["Start at a Tunnel Entrance or another tunnel", ["Aim at the node of a trench", "Aim at the node of a trench or a tunnel"] select ("below" in _piece)] select (0 in (_piece get "levels"))
};
if (_ends findIf {
    _x params ["", "", "_node", "_h"];
    !isNull _node && {_h >= 0} && {!(([_node, _h] call earthworks_fnc_nodeDir) in ([_node] call earthworks_fnc_nodeFree))}
} >= 0) exitWith { "No room for another section at this node" };
private _nodes = (_ends apply { _x#2 }) - [objNull];
private _tunnel = _piece get "tunnel";
// where a tunnel goes on, its next piece may not point too far up or down: the joint would open
if (_tunnel && {_nodes findIf {
    ((_x getVariable "earthworks_node") param [3, 0]) == 1 && {([_x, "earthworks_arms", []] call earthworks_fnc_nodeGet) findIf {
        !isNull _x && {(((_x getVariable "earthworks_pose")#2) vectorDotProduct _up) < 0.974}      // 13 degrees
    } >= 0}
} >= 0}) exitWith { "The ground bends too much for a tunnel" };
private _corr = [_name, _pos, _dir, _up] call earthworks_fnc_trenchFoot;

// sample points: centre line and both shoulders
private _pts = [];
private _firstRoom = count (_piece get "corridor"); private _lastRoom = _firstRoom + ({ (_x param [7, 0]) == 0 } count (_piece get "rooms")) - 1;
{
    _x params ["_ax", "_ay", "_dx", "_dy", "_l2", "_h", "_depth", ["_below", 0]];
    private _len = sqrt _l2;
    private _room = _below > 0 || {_forEachIndex >= _firstRoom && _forEachIndex <= _lastRoom};
    private _n = 1 max ceil (_len / 1.2);
    private _ox = _dy / (_len max 0.01) * (_h + 0.8); private _oy = -_dx / (_len max 0.01) * (_h + 0.8);
    for "_i" from 0 to _n do {
        private _t = _i / _n;
        private _px = _ax + _dx * _t; private _py = _ay + _dy * _t;
        _pts append [[_px, _py, _depth, _room, _below], [_px + _ox, _py + _oy, _depth, false, _below], [_px - _ox, _py - _oy, _depth, false, _below]];
    };
} forEach _corr;

// other trenches
private _reason = "";
private _reach = 0;
{ _reach = _reach max ([_x#0, _x#1] distance2D _pos) } forEach _pts;
{
    private _root = _x;
    if (!isNull _root && {_root distance2D _pos < _reach + 3 + (_root getVariable ["earthworks_radius", 6])} && {!(_root in _ignore)}) then {
        private _links = _root getVariable ["earthworks_links", -1];
        // sections at the same node are at least 90 degrees apart, they fit together
        // (at a way out of a hideout that is only true close to the node: its rooms may lie beside it)
        private _shared = if (_links isEqualType []) then { _links findIf { _x in _nodes } } else { -1 };
        private _look = _pts;
        if (_shared >= 0) then {
            private _node = _links#_shared;
            private _conns = (earthworks_pieces get ((earthworks_defs get (_root getVariable "earthworks_def")) get "piece")) get "connectors";
            _look = if (_shared < count _conns) then { [] } else { _pts select { ([_x#0, _x#1] distance2D _node) > 2.6 } };
        };
        if (_links isEqualType [] && {_look isNotEqualTo []}) then {
            private _oc = _root getVariable "earthworks_foot";       // it never moves
            if (isNil "_oc") then {
                (_root getVariable "earthworks_pose") params ["_op", "_od", "_ou"];
                _oc = [(earthworks_defs get (_root getVariable "earthworks_def")) get "piece", _op, _od, _ou] call earthworks_fnc_trenchFoot;
                _root setVariable ["earthworks_foot", _oc];
            };
            if (_look findIf { ([_x#0, _x#1, _oc] call earthworks_fnc_corridorDist) < 0.95 } >= 0) then {
                private _theirs = (earthworks_pieces get ((earthworks_defs get (_root getVariable "earthworks_def")) get "piece")) get "tunnel";
                _reason = if (_theirs) then { ["There is a tunnel below", "Too close to another tunnel"] select _tunnel } else {
                    ["Too close to another trench", "A tunnel cannot pass under a trench, keep 2 m away"] select _tunnel
                };
            };
        };
    };
    if (_reason != "") exitWith {};
} forEach earthworks_sites;
if (_reason != "") exitWith { _reason };
// between two nodes that are close together: the sections beyond them must not touch each other
if (count _nodes == 2 && {(_nodes#0) distance2D (_nodes#1) < 3.95}) then {
    private _feet = _nodes apply { (([_x, "earthworks_arms", []] call earthworks_fnc_nodeGet) select { !isNull _x }) apply {
        (_x getVariable "earthworks_pose") params ["_op", "_od", "_ou"];
        [(earthworks_defs get (_x getVariable "earthworks_def")) get "piece", _op, _od, _ou] call earthworks_fnc_trenchFoot
    } };
    if ((_feet#0) findIf { private _f = _x; (_feet#1) findIf { [_f, _x] call earthworks_fnc_footGap } >= 0 } >= 0) then { _reason = "Too close to another trench" };
};
if (_reason != "") exitWith { _reason };
// open ends count as well, dug or planned: their ramps need the space. (Not while a whole system from the editor
// is built: ends that are open now are closed by the next section, and where no ramp fits there is a wall)
private _pre = !isNil "earthworks_batch";
if (!_pre && {earthworks_nodes findIf {
    !isNull _x && {((_x getVariable "earthworks_node") param [3, 0]) == 0} && {_x distance2D _pos < _reach + 4} && {!(_x in _nodes)} && {!(_x in _joins)} && {
        ([_x, "earthworks_cap", ["", []]] call earthworks_fnc_nodeGet) params ["_kind", "_pose"];
        (_x getVariable "earthworks_node") params ["_np", "_base"];
        private _h = -1;
        if (_kind == "ramp") then { _h = _pose#1 };
        if (_kind == "") then {
            private _used = []; { if (!isNull _x) then { _used pushBack _forEachIndex } } forEach ([_x, "earthworks_arms", []] call earthworks_fnc_nodeGet);
            if (count _used == 1) then { _h = _base + 30 * (_used#0) + 180 };
        };
        _h >= 0 && {
            private _way = [[_np#0, _np#1, 2 * sin _h, 2 * cos _h, 4, 1]];
            _pts findIf { ([_x#0, _x#1, _way] call earthworks_fnc_corridorDist) < 0.3 } >= 0
        }
    }
} >= 0}) exitWith { "Blocks the way out of another trench" };

// plants and stones on the trench get cleared away when digging starts (see earthworks_fnc_clearGround),
// branches that only reach over it do not matter
private _here = [_pos#0, _pos#1];       // measured flat: _pos is above sea level, the command expects above ground
private _soft = (nearestTerrainObjects [_here, ["TREE", "SMALL TREE", "BUSH"], 14, false, true])
    + ((nearestTerrainObjects [_here, ["ROCK", "ROCKS"], 14, false, true]) select {
        private _p = getPosWorld _x;
        ([_p#0, _p#1, _corr] call earthworks_fnc_corridorDist) < 1.4
    });
private _step = earthworks_cellSize * 0.75;
{
    _x params ["_px", "_py", "_depth", "_room", "_below"];
    private _g = [_px, _py] call earthworks_fnc_origHeight;
    private _plane = _pos#2 - ((_up#0) * (_px - _pos#0) + (_up#1) * (_py - _pos#1)) / (_up#2);
    if (_below > 0) then {
        // A tunnel: what counts is the earth above it (0.4 m from the poles to the ground) and what stands in the ground.
        // More earth than that does no harm
        if (_g - _plane < ([-0.35, -0.15] select _room)) exitWith { _reason = "Not enough earth above the tunnel" };
        if (_g - _plane > 1.5) exitWith { _reason = "Ground too uneven" };
        if (_g - _depth < 0.6) exitWith { _reason = "Too close to the water level" };
        if (!_room) exitWith {};
        // one line down and two across, 1.1 m to both sides
        (_pts#(_forEachIndex + 1)) params ["_sx", "_sy"];
        private _ex = 0.65 * (_sx - _px); private _ey = 0.65 * (_sy - _py);
        private _solid = [];
        {
            _solid append lineIntersectsSurfaces [_x#0, _x#1, objNull, objNull, true, 4, "GEOM", "FIRE"];
        } forEach [[[_px, _py, _g - 0.35], [_px, _py, _plane - 2.7]],
            [[_px - _ex, _py - _ey, _plane - 0.9], [_px + _ex, _py + _ey, _plane - 0.9]], [[_px + _ex, _py + _ey, _plane - 2.2], [_px - _ex, _py - _ey, _plane - 2.2]]];
        {
            private _o = _x#2;
            if (!isNull _o && {!(_o in _ignore)} && {!(_o in _soft)} && {!(_o isKindOf "CAManBase")} && {!(_o isKindOf "earthworks_model_base")}
                && {!(isSimpleObject _o && {"earthworks" in toLowerANSI ((getModelInfo _o)#1)})}) exitWith { _reason = "Something solid stands in the ground here" };
        } forEach _solid;
    };
    if (_below > 0) then { if (_reason != "") then { break }; continue };
    // the logs of a hideout lie 0.25 m below the plane: they must not come out of the ground
    if (abs (_g - _plane) > 0.55 || {_room && {_g - _plane < -0.2}}) exitWith { _reason = "Ground too uneven" };
    if (_g - _depth < 0.6) exitWith { _reason = "Too close to the water level" };
    private _road = [[0, 0], [_step, 0], [-_step, 0], [0, _step], [0, -_step]] findIf { isOnRoad [_px + (_x#0), _py + (_x#1), 0] };
    if (_road >= 0 && {!earthworks_set_roads}) exitWith { _reason = "Too close to a road" };
    if (_road >= 0 && {([_px, _py] nearRoads 30) findIf { (getRoadInfo _x)#8 && {_x distance2D [_px, _py] < 25} } >= 0}) exitWith { _reason = "Too close to a bridge" };
    private _hits = lineIntersectsSurfaces [[_px, _py, _g + 2.2], [_px, _py, _g + 0.05], objNull, objNull, true, 4, "GEOM", "NONE"];
    {
        private _o = _x#2;
        if (!isNull _o && {!(_o in _ignore)} && {!(_o in _soft)} && {!(_o isKindOf "CAManBase")} && {!_pre || {getObjectType _o != 8}}
            && {!(_o isKindOf "earthworks_model_base")}
            && {!(isSimpleObject _o && {"earthworks" in toLowerANSI ((getModelInfo _o)#1)})}) exitWith { _reason = "Something is in the way" };
    } forEach _hits;
    if (_reason != "") exitWith {};
} forEach _pts;
_reason
