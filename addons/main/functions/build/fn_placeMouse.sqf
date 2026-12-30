/* earthworks_fnc_placeMouse  (client) - left click places, right click cancels */
params ["", "_button", "", "", "_shift"];
if (!earthworks_placing || dialog || visibleMap) exitWith { false };
if (_button == 1 && {!isNull (earthworks_pl getOrDefault ["linkA", objNull])}) exitWith {        // joining trenches: choose another end
    { earthworks_pl set _x } forEach [["linkA", objNull], ["linkB", objNull], ["links", []], ["routes", []], ["seen", []], ["reason", "-"]];
    true
};
if (_button == 1) exitWith { call earthworks_fnc_placeEnd; true };
if (_button == 0) exitWith { [_shift] call earthworks_fnc_placeConfirm; true };
false
