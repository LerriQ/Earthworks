/* earthworks_fnc_deployPress  (window, button or double click) - travels to the chosen place */
private _disp = uiNamespace getVariable ["earthworks_deployDisplay", displayNull];
if (isNull _disp) exitWith {};
private _to = [] call earthworks_fnc_deployChosen;
if (isNull _to) exitWith {};
_disp closeDisplay 1;
["earthworks_srvDeploy", [player, earthworks_dw get "from", _to]] call CBA_fnc_serverEvent;
