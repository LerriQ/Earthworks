/*
 * earthworks_fnc_manOrder  (where the Zeus is) - sends the soldiers of a plan to their places
 * Params: [plan (earthworks_fnc_manPlan), quick move: they stand there at once instead of walking? (default false)]
 */
params ["_plan", ["_quick", false]];
{
    _x params ["_unit", "_pos", "_dir"];
    ["earthworks_manPost", [_unit, _pos, _dir, _quick], _unit] call CBA_fnc_targetEvent;
} forEach _plan;