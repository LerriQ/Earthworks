/*
 * earthworks_fnc_aiWaypoint  (where the group is local) - its leader stands at a waypoint inside a trench
 * The engine only ticks off waypoints its own path following has reached, so the next one is started
 * here. That also runs the "on activation" code. Types that mean "stay here" are left as they are.
 * Params: [waypoint]
 */
params ["_wp"];
_wp params ["_group", "_index"];
if (waypointType _wp == "CYCLE") exitWith {      // back to the nearest one before it
    private _all = (waypoints _group) select { (_x#1) > 0 && {(_x#1) < _index} };
    if (_all isEqualTo []) exitWith {};
    private _ds = _all apply { (waypointPosition _x) distance2D (waypointPosition _wp) };
    _group setCurrentWaypoint (_all select (_ds find selectMin _ds));
};
if (waypointType _wp != "MOVE") exitWith {};
(waypointStatements _wp) params [["_condition", "true"], ["_activation", ""]];
if (toLowerANSI _condition != "true" && {_condition != ""} && {"this" in toLowerANSI _condition || {!(call compile _condition isEqualTo true)}}) exitWith {};
// the waypoint's own waiting time
(_group getVariable ["earthworks_aiArrived", [-1, 0]]) params ["_which", "_since"];
if (_which != _index) exitWith { _group setVariable ["earthworks_aiArrived", [_index, time]] };
if (time - _since < (waypointTimeout _wp)#1) exitWith {};
if (_index + 1 < count waypoints _group) exitWith { _group setCurrentWaypoint [_group, _index + 1] };
// Nothing comes after it. A waypoint that exists for a moment only takes the group behind the last one:
// its code runs and the group counts as finished, like after any other waypoint
private _next = _group addWaypoint [getPosATL leader _group, -1];
_group setCurrentWaypoint _next;
deleteWaypoint _next;
