/*
 * earthworks_fnc_aiThere  (where the unit is local) - he has reached his post: the order that brought him there is over
 * In a trench the engine never notices that, it would keep the order above all later ones. To join his own group again
 * is the only thing that clears it for sure (measured). Params: [unit]
 */
params ["_unit"];
_unit setVariable ["earthworks_there", true];         // once is enough
private _g = group _unit; private _l = leader _g;
[_unit] joinSilent _g;
if (leader _g != _l) then { _g selectLeader _l };