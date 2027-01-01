/*
 * earthworks_fnc_preVehicles  (server, from earthworks_fnc_preUnits) - vehicles and crates that were placed on dug ground
 * The editor puts them a hand's breadth into the floor of a pit, or they were there before the pit and hover over it. The game
 * would throw them out of the ground as soon as it moves, sometimes many metres and with the damage of a crash. So they are set
 * down on the floor, clear of the walls, wait until the new ground can carry them, and get through the first seconds unharmed.
 */
private _c = earthworks_cellSize;
private _held = [];
{
    private _v = _x;
    if (!local _v || {!alive _v} || {!isNull attachedTo _v} || {!isNull isVehicleCargo _v} || {!simulationEnabled _v}) then { continue };
    private _p = getPosASL _v;
    (0 boundingBoxReal _v) params ["_lo", "_hi"];
    private _r = 1 max ((_hi#0) max (_hi#1));
    // is anything dug below it?
    private _near = [[0, 0], [_r, 0], [-_r, 0], [0, _r], [0, -_r], [_r, _r], [_r, -_r], [-_r, _r], [-_r, -_r]] findIf { [floor ((_p#0 + _x#0) / _c), floor ((_p#1 + _x#1) / _c)] in earthworks_cells } >= 0;
    // or was something left out there, so that it is buried now?
    if (!_near && {(_p#2) - getTerrainHeightASL _p > -0.5 || {earthworks_preLeft findIf { _x distance2D _p < 15 } < 0}}) then { continue };
    // in a plane or on a bridge above it
    private _over = (_p#2) - (_p call earthworks_fnc_origHeight);
    if (_over > 1.5) then { continue };
    // a crate in a trench, a hideout or a tunnel stays there, everything else stands in the open
    private _inside = _over < -0.6 && {!(_v isKindOf "LandVehicle") && {!(_v isKindOf "Air")}};

    // the size of its hull near the ground: the barrel of a tank may look over the wall
    private _z = (_lo#2) + 0.8;
    private _reach = {          // params: direction in the model [x, y], length of the box
        params ["_dx", "_dy", "_len"];
        private _far = _len + 1; private _best = 0;
        {
            private _from = _v modelToWorldWorld [_dx * _far + _dy * _x, _dy * _far + _dx * _x, _z]; private _to = _v modelToWorldWorld [_dy * _x, _dx * _x, _z];
            { if ((_x#2) isEqualTo _v) exitWith { _best = _best max (_far - (_from vectorDistance (_x#0))) } } forEach (lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 10, "GEOM", "FIRE", true]);
        } forEach [-0.7, 0, 0.7];
        if (_best < 0.3) then { _len } else { _best }
    };
    private _front = [0, 1, _hi#1] call _reach; private _back = [0, -1, abs (_lo#1)] call _reach;
    private _side = ([1, 0, _hi#0] call _reach) max ([-1, 0, abs (_lo#0)] call _reach);

    private _dir = getDir _v;
    private _pits = if (_v isKindOf "LandVehicle") then { (nearestObjects [ASLToAGL _p, ["earthworks_trench_vehicle"], 12, true]) select { private _l = _x worldToModel ASLToAGL _p; abs (_l#0) < 3.4 && {(_l#1) > -8} && {(_l#1) < 5.5} } } else { [] };
    if (_pits isNotEqualTo []) then {
        // 5 m wide, closed in front (+y), the way out is behind
        private _pit = _pits#0; private _pd = getDir _pit; private _l = _pit worldToModel ASLToAGL _p;
        private _turn = (_dir - _pd + 540) mod 360 - 180;
        private _across = (abs sin _turn) * (_front max _back) + (abs cos _turn) * _side;
        if (_across > 2.3) then { _turn = [0, 180] select (abs _turn > 90); _across = _side };
        private _ahead = (((cos _turn) * _front) max (-(cos _turn) * _back)) + (abs sin _turn) * _side;
        private _room = 0 max (2.35 - _across);
        private _w = _pit modelToWorldWorld [(-_room) max ((_l#0) min _room), (_l#1) min (3.6 - _ahead), 0];
        _dir = _pd + _turn; _p set [0, _w#0]; _p set [1, _w#1];
    };

    // the floor below its four ends
    private _f = [sin _dir, cos _dir, 0]; private _s = [cos _dir, -sin _dir, 0];
    private _spot = {
        private _q = _p vectorAdd _this; private _ground = _q call earthworks_fnc_origHeight;
        private _cell = earthworks_cells getOrDefault [[floor (_q#0 / _c), floor (_q#1 / _c)], [[], 0, []]];
        // (above a tunnel the ground carries it, there is no floor to look for)
        if (!_inside && {([_q#0, _q#1, _cell#2] call earthworks_fnc_corridorDist) > 0}) exitWith { _q set [2, _ground]; _q };
        _q set [2, if (_inside) then { (_p#2) + 0.8 } else { _ground + 0.6 }];
        private _hit = [_q, 4, _v] call earthworks_fnc_floorBelow;
        _q set [2, if (_hit isEqualTo []) then { _q call earthworks_fnc_origHeight } else { _hit#0 }]; _q
    };
    private _a = (_f vectorMultiply (0.7 * _front)) call _spot; private _b = (_f vectorMultiply (-0.7 * _back)) call _spot;
    private _l = (_s vectorMultiply (-0.7 * _side)) call _spot; private _d = (_s vectorMultiply (0.7 * _side)) call _spot;
    private _up = vectorNormalized ((_d vectorDiff _l) vectorCrossProduct (_a vectorDiff _b));
    if ((_up#2) < 0.8) then { _up = [0, 0, 1] };           // half over a trench: the game may settle that
    private _mid = ([0, 0, 0] call _spot)#2;
    private _along = (_a#2) + ((_b#2) - (_a#2)) * _front / ((_front + _back) max 0.1);
    _p set [2, 0.06 + (_mid max _along)];
    _held pushBack [_v, isDamageAllowed _v, _p, _dir, _up];
} forEach (entities [["LandVehicle", "Air", "Ship", "ReammoBox_F"], ["StaticWeapon"], true, false]);
if (_held isEqualTo []) exitWith {};

{
    _x params ["_v", "", "_p", "_dir", "_up"];
    _v allowDamage false;
    _v enableSimulationGlobal false;
    private _f = [sin _dir, cos _dir, 0];
    _v setVectorDirAndUp [vectorNormalized (_f vectorDiff (_up vectorMultiply (_f vectorDotProduct _up))), _up];
    _v setPosASL _p;
} forEach _held;

// (nothing of this runs before the briefing is over)
[{
    { (_x#0) enableSimulationGlobal true; (_x#0) setVelocity [0, 0, -0.1] } forEach _this;
    private _calm = [{
        params ["_held"];
        {
            private _v = _x#0;
            // whoever drives away does so
            if (local _v && {!isEngineOn _v} && {vectorMagnitude velocity _v > 0.8}) then { _v setVelocity [0, 0, -0.5 max ((velocity _v)#2) min 0] };
        } forEach _held;
    }, 0, _this] call CBA_fnc_addPerFrameHandler;
    [{
        params ["_held", "_calm"];
        [_calm] call CBA_fnc_removePerFrameHandler;
        { _x params ["_v", "_was"]; if (!isNull _v && _was) then {
            // Everybody has a switch of his own for it, and the one of the owner counts: with a player at the wheel the vehicle has moved to his
            // machine in the meantime. Ours would count again as soon as he leaves the game.
            ["earthworks_vehDamage", [_v]] call CBA_fnc_globalEvent;
            if (!local _v) then { _v addEventHandler ["Local", { params ["_v", "_mine"]; if (_mine) then { _v allowDamage true; _v removeEventHandler [_thisEvent, _thisEventHandler] } }] };
        } } forEach _held;
    }, [_this, _calm], 4] call CBA_fnc_waitAndExecute;
    // A vehicle at rest is not sent over the network again. Who was still loading in the first moment would see it where the editor had it,
    // half in the ground: a breath of movement sends it once more.
    if (isMultiplayer) then { { [{ { private _v = _x#0; if (!isNull _v && {local _v} && {!isEngineOn _v} && {vectorMagnitude velocity _v < 0.1}) then { _v setVelocity [0, 0, 0.05] } } forEach _this }, _this, _x] call CBA_fnc_waitAndExecute } forEach [6, 15, 30, 60] };
}, _held, 0.5] call CBA_fnc_waitAndExecute;
