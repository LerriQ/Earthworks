/*
 * earthworks_fnc_workAnim - digging animation for a local unit. Params: [unit, on?]
 * Asks the game once and lets it walk through its own moves (sling the rifle, stand up, dig); the animation then loops
 * by itself. It is never restarted while it runs: that made the camera jump.
 * Returns true while the unit digs (or if it cannot play the animation at all: the work goes on then).
 */
params ["_unit", "_on"];
private _digs = animationState _unit in ["earthworks_dig", "earthworks_ready"];
private _asked = _unit getVariable ["earthworks_animAsked", -1];
if (_on) exitWith {
    if (_digs) exitWith {
        if (_asked >= 0) then { _unit setVariable ["earthworks_animAsked", nil]; _unit setVariable ["earthworks_animFailed", nil] };
        true
    };
    if (_asked < 0 || {diag_tickTime < _asked}) then {
        _unit setVariable ["earthworks_animAsked", diag_tickTime];
        _unit setVariable ["earthworks_animWeapon", currentWeapon _unit];
        _unit playMoveNow "earthworks_dig";
    } else {
        // stuck in a move that leads nowhere
        if (diag_tickTime - _asked > 8 && {!(_unit getVariable ["earthworks_animFailed", false])}) then {
            _unit setVariable ["earthworks_animFailed", true];
            [_unit, "earthworks_dig"] remoteExecCall ["switchMove"];
        };
    };
    diag_tickTime - _asked > 9 && {_unit getVariable ["earthworks_animFailed", false]}
};
if (_asked >= 0) then { _unit setVariable ["earthworks_animAsked", nil] };
_unit setVariable ["earthworks_animFailed", nil];
// a movement key has already led to one of the ways out, not always to the one that fits the weapon
private _now = animationState _unit;
private _leaves = _now == "earthworks_sling" || {(_now select [0, 9]) == "earthworks_out"};
if ((_asked >= 0 || {_digs} || {_leaves}) && {alive _unit} && {lifeState _unit != "INCAPACITATED"} && {isNull objectParent _unit}) then {
    // with the rifle on the back the game may say that no weapon is in use
    private _weapon = currentWeapon _unit;
    if (_weapon == "") then { _weapon = _unit getVariable ["earthworks_animWeapon", ""] };
    private _i = [primaryWeapon _unit, handgunWeapon _unit, secondaryWeapon _unit] findIf { _x != "" && {_x == _weapon} };
    if (_i < 0) then { _i = [0, 3] select (_weapon == "" || {primaryWeapon _unit == ""}) };
    private _to = if (_digs || {_leaves}) then {
        ["earthworks_outRfl", "earthworks_outPst", "earthworks_outLnr", "earthworks_outNon"]
    } else {
        // not there yet: turn round
        ["AmovPercMstpSrasWrflDnon", "AmovPercMstpSrasWpstDnon", "AmovPercMstpSrasWlnrDnon", "AmovPercMstpSnonWnonDnon"]
    };
    // always, even when he is there already: the game keeps the last playMoveNow in mind and would go back to digging
    _unit playMoveNow (_to select _i);
};
false
