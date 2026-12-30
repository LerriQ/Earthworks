/*
 * earthworks_fnc_climb  (where the unit is local)
 * Lifts somebody out of a trench within a second: up first, then over the edge, without a jerk of the camera.
 * Params: [unit, position on the bank ASL, code to run at the top (gets the unit)]
 */
params ["_unit", "_to", ["_after", {}]];
if (_unit getVariable ["earthworks_climbs", false]) exitWith {};
_unit setVariable ["earthworks_climbs", true];
private _weapon = currentWeapon _unit;
// over sandbags he has to go higher
private _over = (lineIntersectsObjs [[(getPosASL _unit)#0, (getPosASL _unit)#1, (_to#2) + 0.62], [_to#0, _to#1, (_to#2) + 0.62], _unit]) findIf { _x isKindOf "earthworks_up_par_base" } >= 0;
private _hop = [0, 0.8] select _over;
private _move = "AovrPercMstp" + (if (_weapon == "") then { "SnonWnon" } else { ["SrasWrfl", "SrasWpst"] select (_weapon == handgunWeapon _unit) }) + "Df";
if (isClass (configFile >> "CfgMovesMaleSdr" >> "States" >> _move)) then { _unit playMoveNow _move };
[{
    params ["_args", "_handle"];
    _args params ["_unit", "_from", "_to", "_start", "_after", "_hop"];
    private _t = (time - _start) / 0.95;
    private _off = !alive _unit || {!local _unit} || {!isNull objectParent _unit} || {!(lifeState _unit in ["HEALTHY", "INJURED"])};
    if (!_off) then {
        private _ease = { private _v = 0 max (1 min _this); _v * _v * (3 - 2 * _v) };
        private _up = (_t / 0.6) call _ease;
        private _over = ((_t - 0.45) / 0.55) call _ease;
        _unit setPosASL [
            (_from#0) + _over * ((_to#0) - (_from#0)),
            (_from#1) + _over * ((_to#1) - (_from#1)),
            (_from#2) + _up * ((_to#2) + 0.05 - (_from#2)) + _hop * _up * (1 - (((_t - 0.72) / 0.28) call _ease))
        ];
        _unit setVelocity [0, 0, 0];
    };
    if (_off || _t >= 1) then {
        [_handle] call CBA_fnc_removePerFrameHandler;
        _unit setVariable ["earthworks_climbs", nil];
        if (!_off) then { _unit call _after };
    };
}, 0, [_unit, getPosASL _unit, _to, time, _after, _hop]] call CBA_fnc_addPerFrameHandler;
