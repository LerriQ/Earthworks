/*
 * earthworks_fnc_mayBuild - may this unit place this thing? (settings "Who can build" and "Who can build what")
 * Params: [unit, definition id]
 * earthworks_who_<segment of the wheel>: 0 = whoever may use the wheel, 1 = engineers, 2 = everybody, 3 = nobody
 */
params ["_unit", "_id"];
if (_id in earthworks_leftOut) exitWith { false };
private _who = missionNamespace getVariable ["earthworks_who_" + (earthworks_catOf getOrDefault [_id, ""]), 0];
if (_who == 3) exitWith { false };
if (_who == 0) exitWith { [_unit] call earthworks_fnc_canBuild };
private _own = _unit getVariable "earthworks_canBuild";        // (a mission decides for one unit)
if (!isNil "_own") exitWith { _own };
earthworks_set_role != 3 && {_who == 2 || {[_unit] call earthworks_fnc_isEngineer}}
