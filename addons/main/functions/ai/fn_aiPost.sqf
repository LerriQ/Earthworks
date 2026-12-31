/*
 * earthworks_fnc_aiPost  (server, or where the unit is local) - this soldier holds the place where he stands now
 * Without it a group closes up behind its leader and a manned trench is empty after a minute. He goes back
 * there after a fight, until his group gets a waypoint that leads away or a player takes it over
 * (earthworks_fnc_aiTrench). The engine's group leader and LAMBS would send him out to attack: switched off as long
 * as he has a post.
 * Params: [unit, hold? (default true), place ASL and heading (default: where he is)]
 */
params ["_unit", ["_on", true], ["_pos", []], ["_dir", 0]];
if (_on) then {
    if (_pos isEqualTo []) then { _pos = getPosASL _unit; _dir = getDir _unit };
    _unit setVariable ["earthworks_post", [_pos, _dir], true];
    if (_unit getVariable ["earthworks_postLook", false]) then { _unit doWatch objNull };
    _unit setVariable ["earthworks_postLook", nil];
    _unit setVariable ["lambs_danger_disableAI", true, true];
    group _unit setVariable ["lambs_danger_disableGroupAI", true, true];
    if (attackEnabled group _unit) then { group _unit enableAttack false; group _unit setVariable ["earthworks_attack", true, true] };
} else {
    if (isNil { _unit getVariable "earthworks_post" }) exitWith {};
    _unit setVariable ["earthworks_post", nil, true];
    // (from a garrison tool, see earthworks_fnc_aiGarrison: it is over there as well)
    if ((_unit getVariable ["earthworks_garrison", 0]) > 0) then {
        _unit setVariable ["earthworks_garrison", nil, true];
        if (_unit getVariable ["zen_ai_garrisoned", false]) then { _unit setVariable ["zen_ai_garrisoned", false, true] };
        if ((group _unit getVariable ["lambs_main_currentTactic", ""]) isEqualTo "taskGarrison") then { group _unit setVariable ["lambs_main_currentTactic", nil] };
    };
    _unit setVariable ["earthworks_postLook", nil];
    _unit doWatch objNull;
    _unit setVariable ["lambs_danger_disableAI", nil, true];
    group _unit setVariable ["lambs_danger_disableGroupAI", nil, true];
    if (group _unit getVariable ["earthworks_attack", false]) then { group _unit enableAttack true; group _unit setVariable ["earthworks_attack", nil, true] };
};