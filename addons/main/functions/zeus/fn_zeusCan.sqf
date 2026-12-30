/* earthworks_fnc_zeusCan - show the entry in the right click menu? Params: [position ASL, groups] */
params ["_at", "_groups"];
if (earthworks_sites isEqualTo []) exitWith { false };
([_at, _groups] call earthworks_fnc_zeusWho) params ["_from", "_men"];
_men isNotEqualTo [] && {earthworks_sites findIf { !isNull _x && {_x getVariable ["earthworks_built", false]} && {(_x getVariable ["earthworks_links", -1]) isEqualType []} && {_x distance2D _from < 250} } >= 0}