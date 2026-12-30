/* earthworks_fnc_deployChosen  (window) - the place in the chosen row, or objNull */
private _row = lnbCurSelRow ((uiNamespace getVariable ["earthworks_deployDisplay", displayNull]) displayCtrl 10);
if (_row < 0) then { objNull } else { (earthworks_dw get "rows") param [_row, objNull] }
