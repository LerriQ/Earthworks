/* earthworks_fnc_keyWheel  (client) - keybind: open the wheel, or leave placement */
if (!isNull curatorCamera || dialog) exitWith { false };
if (earthworks_placing) exitWith { call earthworks_fnc_placeEnd; true };
if (vehicle player != player) exitWith { false };
if !([player] call earthworks_fnc_canUseWheel) exitWith {
    private _why = if ([player] call earthworks_fnc_canBuild) then { "You cannot build right now" } else {
        ["Your role cannot use the build wheel. You can still help to dig", "Building is switched off in this mission"] select (earthworks_set_role == 3)
    };
    [_why, true] call earthworks_fnc_notify;
    true
};
call earthworks_fnc_openWheel;
true
