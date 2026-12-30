/*
 * earthworks_fnc_aiLead  (where the unit is local)
 * Walks a soldier along the given points, like the game's own men walk on open ground: never turning faster than they do
 * (150 degrees a second, measured), slower in narrow curves, behind others and at the end. Somebody who is on his way
 * already goes on with the new points from where he is, without a stop.
 * Params: [unit, points, heading at the end (-1 = as he comes), follow this man, at this distance along the way]
 *         Who follows somebody has no end: he keeps his distance and stands when the other one stands.
 * earthworks_aiLed: [[unit, points, state (hash map), -, time limit], ...]. The handler only exists while somebody walks.
 */
params ["_unit", "_way", ["_face", -1], ["_behind", objNull], ["_gap", 0]];
private _from = getPosASL _unit;
private _len = 0; private _q = _from;
{ _len = _len + (_x distance2D _q); _q = _x } forEach _way;
if (_len < 0.5) exitWith {};
// to a place at the wall he goes slantwise from the lane and the last steps along the wall: straight at the wall he
// would roll on into the boards when he stops
if (_face >= 0) then {
    private _end = _way select -1; private _c = earthworks_cellSize;
    private _wall = {
        params ["_qx", "_qy"];
        private _cl = earthworks_cells getOrDefault [[floor (_qx / _c), floor (_qy / _c)], [[], 0, []]];
        [_qx, _qy, (_cl#2) + (_cl param [3, []])] call earthworks_fnc_corridorDist
    };
    _way = +_way;
    while { count _way > 1 && {(_way select -2) distance2D _end < 2.3} } do {
        private _a = if (count _way > 2) then { _way select -3 } else { _from };
        if ([0.25, 0.5, 0.75] findIf { ((vectorLinearConversion [0, 1, _x, _a, _end]) call _wall) > -0.34 } >= 0) exitWith {};
        _way deleteAt (count _way - 2);
    };
    private _a = if (count _way > 1) then { _way select -2 } else { _from };
    private _along = ((_end#0) - (_a#0)) * cos _face - ((_end#1) - (_a#1)) * sin _face;
    if (abs _along > 1) then {
        // (a bit further from the wall than the place itself: he comes a little closer until he goes straight)
        private _s = ([-1.1, 1.1] select (_along < 0)) * (1 min (abs _along / 2));
        private _b = _end vectorAdd [_s * cos _face - 0.12 * sin _face, -_s * sin _face - 0.12 * cos _face, 0];
        if ((_b call _wall) < -0.3) then { _way insert [count _way - 1, [_b]] };
    };
};
private _calm = combatBehaviour _unit in ["CARELESS", "SAFE"] || {speedMode _unit == "LIMITED"};
private _until = time + 6 + _len / ([2, 1] select _calm);
if (!isNull _behind) then { _until = time + 8 };
(expectedDestination _unit) params ["_dest", "_mode"];
([[_from] + _way] call earthworks_fnc_aiPath) params ["_line", "_next"];
private _fresh = [
    ["line", _line], ["next", _next], ["k", 0], ["mode", _mode], ["dest", _dest], ["face", _face], ["behind", _behind], ["gap", _gap],
    ["end", _way select -1], ["there", false], ["near", -1]
];
private _k = earthworks_aiLed findIf { (_x#0) == _unit };
if (_k >= 0) exitWith {
    private _e = earthworks_aiLed#_k;
    _e set [1, _way]; _e set [4, _until];
    { (_e#2) set _x } forEach _fresh;
};

// pace and posture follow the behaviour
private _weapon = currentWeapon _unit;
if (_weapon != "" && {_weapon != primaryWeapon _unit} && {_weapon != handgunWeapon _unit}) then {
    _weapon = primaryWeapon _unit;
    if (_weapon != "") then { _unit selectWeapon _weapon };
};
private _body = ["AmovPerc", "AmovPknl"] select (combatBehaviour _unit in ["COMBAT", "STEALTH"]);
// who feels safe carries his weapon low, like the game's men
private _hands = if (_weapon == "") then { "SnonWnon" } else {
    (["Sras", "Slow"] select (_calm && {_body == "AmovPerc"})) + (["Wrfl", "Wpst"] select (_weapon == handgunWeapon _unit))
};
private _key = _body + _hands + str _calm;
private _gaits = earthworks_aiGaits get _key;
if (isNil "_gaits") then {
    private _states = configFile >> "CfgMovesMaleSdr" >> "States";
    // standing, walking, quick steps, running, running fast: the first of each that exists
    _gaits = [["Mstp%1Dnon"], ["Mwlk%1Df_ver2", "Mwlk%1Df"], ["Mtac%1Df", "Mrun%1Df"], ["Mrun%1Df_ldst", "Mrun%1Df"], ["Meva%1Df", "Mrun%1Df"]] apply {
        private _names = _x apply { toLowerANSI (_body + format [_x, _hands]) };
        _names param [_names findIf { isClass (_states >> _x) }, _names select -1]
    };
    if (_calm && {_body == "AmovPerc"}) then { { _gaits set [_x, _gaits#1] } forEach [2, 3, 4] };
    { _gaits pushBack toLowerANSI (_body + format ["Mstp%1Dnon_", _hands] + _x) } forEach ["turnL", "turnR"];
    earthworks_aiGaits set [_key, _gaits];
};

if ((_unit getVariable ["earthworks_aiWatch", -1]) >= 0) then { [_unit, -1] call earthworks_fnc_aiWatch };
_unit disableAI "ANIM";
_unit setVariable ["earthworks_aiLeading", true, true];
private _s = createHashMapFromArray (_fresh + [
    ["gaits", _gaits], ["pace", 0], ["want", 3], ["change", 0], ["anim", ""], ["dir", getDir _unit], ["step", []], ["stepT", time], ["turnT", time], ["rate", 0], ["side", 0], ["sideTo", 0],
    ["look", 0], ["orders", time + 1], ["at", _from], ["stuck", -1], ["past", objNull], ["started", time], ["idle", -1]
]);
earthworks_aiLed pushBack [_unit, _way, _s, 0, _until];
if (count earthworks_aiLed > 1) exitWith {};
earthworks_aiLedT = time;
[earthworks_fnc_aiStep, 0] call CBA_fnc_addPerFrameHandler;
