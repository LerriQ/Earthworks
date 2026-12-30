/* earthworks_fnc_wheelClick  (client) - left click selects, right click goes back. Params: [display, button] */
params ["_d", "_button"];
if (_button == 1) exitWith {
    if (earthworks_wheelCat == "") then { closeDialog 2 } else { _d setVariable ["earthworks_page", 0]; [_d, ""] call earthworks_fnc_wheelFill };
};
if (_button != 0) exitWith {};
private _hover = _d getVariable ["earthworks_hover", -1];
if (_hover < 0) exitWith {};
((_d getVariable "earthworks_items") select _hover) params ["", "", "", "", "_problem", "_data"];
if (_problem != "") exitWith { playSoundUI ["addItemFailed", 0.8] };
switch (_data#0) do {
    case "cat": { _d setVariable ["earthworks_page", 0]; [_d, _data#1] call earthworks_fnc_wheelFill };
    case "page": { _d setVariable ["earthworks_page", (_d getVariable "earthworks_page") + 1]; [_d, earthworks_wheelCat] call earthworks_fnc_wheelFill };
    case "item": {
        closeDialog 1;
        // wait for the mouse button to come up, so the click does not place anything yet
        [{ [_this] call earthworks_fnc_startPlacement }, _data#1, 0.15] call CBA_fnc_waitAndExecute;
    };
};
