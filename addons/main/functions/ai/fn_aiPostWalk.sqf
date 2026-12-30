/*
 * earthworks_fnc_aiPostWalk  (where the unit is local, once a second) - a soldier is still far from his post in a trench
 * The engine brings him near it, earthworks_fnc_aiTrench takes over a few metres before the trench. Param: unit
 */
params ["_unit"];
if (time < (_unit getVariable ["earthworks_postGo", 0]) || {!isNull objectParent _unit} || {!alive _unit} || {captive _unit}) exitWith {};
_unit setVariable ["earthworks_postGo", time + 6];
if (!unitReady _unit && {speed _unit > 1}) exitWith {};     // on his way
[_unit, (_unit getVariable "earthworks_post")#0] call earthworks_fnc_aiMove;