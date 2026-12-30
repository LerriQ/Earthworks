/*
 * earthworks_fnc_aiStuck  (where the unit is local, once a second for soldiers outside of trenches)
 * With a closed ring of trenches between a soldier and his goal the engine finds no way: he stands still
 * and gives up after some seconds. Then he goes straight through the trench: in here, out on the other side
 * (earthworks_fnc_aiRoute).
 * Param: unit   Returns: true when he was sent
 */
params ["_unit"];
if (speed _unit > 1) exitWith { _unit setVariable ["earthworks_aiStill", nil]; false };
(expectedDestination _unit) params ["_goal", "_mode"];
private _need = 3;
private _wants = if (_mode == "LEADER PLANNED") then { !unitReady _unit && {_unit distance2D _goal > 4} } else {
    private _leader = leader _unit;
    _goal = getPosASL _leader;
    _need = 6;
    _unit != _leader && {alive _leader} && {_unit distance2D _goal > 20} && {currentCommand _unit in ["", "MOVE"]}
};
if (!_wants || {_unit getVariable ["earthworks_aiLeading", false]} || {captive _unit} || {!(lifeState _unit in ["HEALTHY", "INJURED"])}
    || {(["PATH", "MOVE", "ANIM"] findIf { !(_unit checkAIFeature _x) }) >= 0}) exitWith { _unit setVariable ["earthworks_aiStill", nil]; false };
private _n = 1 + (_unit getVariable ["earthworks_aiStill", 0]);
_unit setVariable ["earthworks_aiStill", _n];
// in a fight soldiers often wait behind cover
if (_n < _need + ([0, 8] select (combatBehaviour _unit == "COMBAT"))) exitWith { false };
private _p = getPosASL _unit;
private _d = [_p, _goal, 60] call earthworks_fnc_aiAhead;
if (_d < 0) exitWith { false };
private _h = _p getDir _goal;
private _to = [(_p#0) + (_d + 1.2) * sin _h, (_p#1) + (_d + 1.2) * cos _h];
_to pushBack (_to call earthworks_fnc_origHeight);
if ((lineIntersectsSurfaces [_p vectorAdd [0, 0, 1], _to vectorAdd [0, 0, 1], _unit, objNull, true, 4, "GEOM", "NONE"]) findIf {
    !isNull (_x#2) && {!((_x#2) isKindOf "CAManBase")} && {!((_x#2) isKindOf "earthworks_model_base")}
} >= 0) exitWith { false };
_unit setVariable ["earthworks_aiStill", nil];
[_unit, [_to]] call earthworks_fnc_aiLead;
true
