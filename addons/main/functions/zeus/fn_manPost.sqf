/*
 * earthworks_fnc_manPost  (where the unit is local, event) - go to that place in a trench and hold it
 * Older orders of his group are forgotten.
 * Params: [unit, position ASL, heading, at once?, by a garrison tool? (then its waypoints and marks stay)]
 */
params ["_unit", "_pos", "_dir", "_once", ["_tool", false]];
if (!alive _unit || {isPlayer _unit} || {!isNull objectParent _unit}) exitWith {};
private _g = group _unit;
// (the engine still remembers where he was going: that is no new order)
if (currentWaypoint _g < count waypoints _g) then { _g setVariable ["earthworks_lastWp", waypointPosition [_g, currentWaypoint _g]] };
if (!_tool) then { for "_i" from (count waypoints _g - 1) to 1 step -1 do { deleteWaypoint [_g, _i] } };
// (from a garrison tool)
if (!(_unit getVariable ["earthworks_aiHold", false])) then { _unit enableAI "PATH" };
if (!_tool) then { _unit setVariable ["earthworks_garrison", nil, true] };
if (!_tool && {_unit getVariable ["zen_ai_garrisoned", false]}) then { _unit setVariable ["zen_ai_garrisoned", false, true] };
[_unit, true, _pos, _dir] call earthworks_fnc_aiPost;
if (_once) then {
    { if ((_x#0) == _unit) then { _x set [4, 0] } } forEach earthworks_aiLed;       // he was on his way
    _unit switchMove "";                // (who was running would slide on for a metre or two)
    _unit setVelocity [0, 0, 0];
    _unit setPosASL _pos;
    _unit setDir _dir;
    _unit setDestination [ASLToATL _pos, "DoNotPlan", true];
    // earthworks_fnc_aiTrench would notice him up to a second later, until then the engine walks him back to his group
    _unit disableAI "PATH";
    _unit setVariable ["earthworks_aiHold", true, true];
    earthworks_aiNear pushBackUnique _unit;
    earthworks_aiHeld pushBackUnique _unit;
} else {
    // (who is in a trench already is led there, he only has to forget where he was sent before)
    if (_unit getVariable ["earthworks_aiHold", false]) then { [_unit] call earthworks_fnc_aiThere } else { [_unit, _pos] call earthworks_fnc_aiMove };
    _unit setVariable ["earthworks_postGo", time + 6];           // see earthworks_fnc_aiPostWalk
};