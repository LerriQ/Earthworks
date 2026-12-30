/*
 * earthworks_fnc_aiFight  (where the unit is local) - a soldier in a trench who has nowhere to go
 * Left alone, the engine lets him lie down in the lane, where he sees nothing. If he knows an enemy he
 * steps up to the wall on that side and shoots over the edge standing; under fire he crouches, which
 * also brings him back down into the lane. Postures set by a mission or by Zeus keep priority.
 * Params: [unit, strips nearby ([] = he stays where he is), metres below the ground, sentry?]
 *         A sentry never lies down: he looks over the edge, also after a fight. That is everybody in an open trench who is not at ease
 */
params ["_unit", "_strips", "_low", ["_sentry", false]];
if (time < (_unit getVariable ["earthworks_aiFight", 0])) exitWith {};
_unit setVariable ["earthworks_aiFight", time + 1.5 + random 1];
private _foe = _unit findNearestEnemy _unit;
private _down = getSuppression _unit > 0.35;
// (men who are told to hold their fire stay out of sight)
private _fight = !isNull _foe && {_unit distance2D _foe < 500} && {!_down} && {!(unitCombatMode _unit in ["BLUE", "GREEN"])};
private _quiet = unitCombatMode _unit in ["BLUE", "GREEN"] || {combatBehaviour _unit == "STEALTH"};
private _posture = if (_fight) then { "UP" } else {
    if (_sentry) exitWith { ["UP", "MIDDLE"] select (_down || _quiet) };
    ["AUTO", "MIDDLE"] select (_down || {combatBehaviour _unit in ["COMBAT", "STEALTH"]})
};
// (the game's danger script changes it as well: a sentry would stay on the ground)
if ((_unit getVariable ["earthworks_aiPosture", "AUTO"]) != _posture || {_sentry && {toUpperANSI unitPos _unit != _posture}}) then {
    _unit setVariable ["earthworks_aiPosture", _posture, true];
    _unit setUnitPosWeak _posture;
};
if (!_fight || {_low < 1.2} || {_strips isEqualTo []}) exitWith {};
(getPosASL _unit) params ["_px", "_py", "_pz"];
private _ds = _strips apply { [_px, _py, [_x]] call earthworks_fnc_corridorDist };
(_strips select (_ds find selectMin _ds)) params ["_ax", "_ay", "_dx", "_dy", "_l2"];
private _t = ((_px - _ax) * _dx + (_py - _ay) * _dy) / _l2;
private _len = sqrt _l2;
private _rx = _dy / _len; private _ry = -_dx / _len;
if (((getPosASL _foe)#0 - _px) * _rx + ((getPosASL _foe)#1 - _py) * _ry < 0) then { _rx = -_rx; _ry = -_ry };
private _to = [_ax + _t * _dx + 0.74 * _rx, _ay + _t * _dy + 0.74 * _ry, _pz + 0.35];
// sandbags on that edge: to the nearest slot that nobody uses
private _slots = (call earthworks_fnc_aiPlaces) select { (_x param [3, false]) && {(_x#0) distance2D _to < 2.7} && {(sin (_x#1)) * _rx + (cos (_x#1)) * _ry > 0.7} };
private _none = false;
if (_slots isNotEqualTo []) then {
    private _men = ((ASLToAGL _to) nearEntities ["CAManBase", 4]) select { _x != _unit && {alive _x} };
    _slots = (_slots select { private _s = _x#0; _men findIf { _x distance2D _s < 0.8 } < 0 }) apply { [(_x#0) distance2D _unit, _x#0] };
    _slots sort true;
    if (_slots isEqualTo []) then { _none = true } else { _to = _slots#0#1; if (_to distance2D _unit < 0.35) then { _none = true } };
};
if (_none) exitWith {};
if (([_to#0, _to#1, _strips] call earthworks_fnc_corridorDist) > -0.3) exitWith {};
if (((ASLToAGL _to) nearEntities ["CAManBase", 0.8]) findIf { _x != _unit && {alive _x} } >= 0) exitWith {};
[_unit, [_to]] call earthworks_fnc_aiLead;
