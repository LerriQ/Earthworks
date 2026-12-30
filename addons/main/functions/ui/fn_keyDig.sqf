/* earthworks_fnc_keyDig  (client) - keybind: start or stop working */
if (!isNull curatorCamera || {!isNull (findDisplay 49)}) exitWith { false };
if (earthworks_working) exitWith { earthworks_working = false; true };
if (earthworks_placing || {isNull earthworks_target}) exitWith { false };
[earthworks_target, 1] call earthworks_fnc_workStart;
true
