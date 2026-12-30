/* earthworks_fnc_manLeave  (where the Zeus is) - these groups give up their posts and follow their leaders again. Params: [groups] */
params ["_groups"];
{ { ["earthworks_manFree", [_x], _x] call CBA_fnc_targetEvent } forEach units _x } forEach _groups;