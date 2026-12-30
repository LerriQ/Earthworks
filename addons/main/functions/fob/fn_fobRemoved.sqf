/* earthworks_fnc_fobRemoved  (server) */
params ["_root"];
earthworks_fobs = (missionNamespace getVariable ["earthworks_fobs", []]) select { !isNull _x && {_x != _root} };
publicVariable "earthworks_fobs";
