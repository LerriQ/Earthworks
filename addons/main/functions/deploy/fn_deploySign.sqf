/* earthworks_fnc_deploySign  (every machine, event of its class) - a Deployment Point has come into being. Params: [object] */
params ["_sign"];
if (is3DEN) exitWith {};
if (isNil "earthworks_signs") then { earthworks_signs = [] };
earthworks_signs pushBackUnique _sign;
