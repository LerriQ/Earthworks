/* earthworks_fnc_hud  (client) - progress bar. Params: [title, 0..1] */
params ["_title", "_p"];
private _d = uiNamespace getVariable ["earthworks_hudDisplay", displayNull];
if (isNull _d) then {       // a loaded savegame has no displays
    "earthworks_hud" cutRsc ["earthworks_hud", "PLAIN", 0, false];
    _d = uiNamespace getVariable ["earthworks_hudDisplay", displayNull];
};
if (isNull _d) exitWith {};
(_d displayCtrl 1) ctrlSetText format ["%1   %2%3", _title, round (_p * 100), "%"];
private _back = ctrlPosition (_d displayCtrl 2);
private _bar = _d displayCtrl 3;
_bar ctrlSetPosition [_back#0, _back#1, (_back#2) * (0 max (1 min _p)), _back#3];
_bar ctrlCommit 0;
