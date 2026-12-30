/*
 * earthworks_fnc_aiClimb  (where the unit is local)
 * Over the edge and out: for soldiers in trenches without any way out (a closed loop, earth walls at both ends).
 * Params: [unit, where he wants to go]   Returns: true when he is on his way
 */
params ["_unit", "_dest"];
private _to = [_unit, _unit getDir _dest] call earthworks_fnc_climbSpot;
if (_to isEqualTo []) exitWith { false };
_unit setVariable ["earthworks_aiThink", time + 1.5];
_unit setVariable ["earthworks_aiGoal", expectedDestination _unit];
[_unit, _to, {
    // The engine plans his way again from here. It may have given up the order during the climb: then he
    // goes where he wanted to go before
    _this call earthworks_fnc_aiRelease;
    earthworks_aiHeld = earthworks_aiHeld - [_this];
    (expectedDestination _this) params ["_d", "_m"];
    if (_m != "LEADER PLANNED") then { (_this getVariable ["earthworks_aiGoal", [[0, 0, 0], ""]]) params ["_was", "_mode"]; _d = _was; _m = _mode };
    if (_this == leader _this && {_m == "LEADER PLANNED"}) then { _this setDestination [_d, _m, true] };
}] call earthworks_fnc_climb;
true
