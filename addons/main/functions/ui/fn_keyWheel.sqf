/* earthworks_fnc_keyWheel  (client) - keybind: open the wheel, or leave placement */
if (!isNull curatorCamera || dialog) exitWith { false };
if (earthworks_placing) exitWith { call earthworks_fnc_placeEnd; true };
if (vehicle player != player) exitWith { false };
if !([player] call earthworks_fnc_canUseWheel) exitWith {
    [["Your role cannot use the build wheel. You can still help to dig", "You cannot build right now"] select ([player] call earthworks_fnc_canBuild), true] call earthworks_fnc_notify;
    true
};
call earthworks_fnc_openWheel;
true
