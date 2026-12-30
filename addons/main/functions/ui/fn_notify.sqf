/* earthworks_fnc_notify  (client) - short message. Params: [text, isProblem] */
params ["_text", ["_bad", false]];
if (!hasInterface) exitWith {};
"earthworks_msg" cutRsc ["earthworks_message", "PLAIN", 0, false];
private _d = uiNamespace getVariable ["earthworks_msgDisplay", displayNull];
if (isNull _d) exitWith {};
(_d displayCtrl 1) ctrlSetStructuredText parseText format ["<t align='center' shadow='2' color='%2'>%1</t>", _text, ["#ffffff", "#ff8060"] select _bad];
if (_bad) then { playSoundUI ["addItemFailed", 0.7] } else { playSoundUI ["addItemOK", 0.7] };
