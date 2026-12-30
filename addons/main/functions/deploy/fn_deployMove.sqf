/*
 * earthworks_fnc_deployMove  (where the unit is local, event) - puts him there. Players see a short black screen, the AI
 * moves at the same moment. Params: [unit, position ASL, heading, into a hideout?, name of the place]
 */
params ["_unit", "_pos", "_dir", "_in", "_name"];
if (!alive _unit) exitWith {};
private _me = hasInterface && {_unit == player};
if (_me) then { "earthworks_deploy" cutText ["", "BLACK OUT", 0.35, true] };
[{
    params ["_unit", "_pos", "_dir", "_in", "_name", "_me"];
    if (alive _unit && {([_unit] call earthworks_fnc_deployCan) == ""}) then {
        // (who was running would slide on for a metre or two)
        if (vectorMagnitude velocity _unit > 0.5) then { _unit switchMove "" };
        _unit setVelocity [0, 0, 0];
        _unit setDir _dir;
        _unit setPosASL _pos;
        if (!_me) then {
            { if ((_x#0) == _unit) then { _x set [4, 0] } } forEach earthworks_aiLed;       // he was on his way in a trench
            if (!isNil { _unit getVariable "earthworks_post" }) then { [_unit, false] call earthworks_fnc_aiPost };
            _unit setVariable ["earthworks_aiPlace", nil];
            if (_in) then {
                // earthworks_fnc_aiTrench would notice him up to a second later, until then the engine walks him into the wall
                _unit disableAI "PATH";
                _unit setVariable ["earthworks_aiHold", true, true];
                earthworks_aiNear pushBackUnique _unit;
                earthworks_aiHeld pushBackUnique _unit;
            } else {
                if (_unit getVariable ["earthworks_aiHold", false]) then { _unit call earthworks_fnc_aiRelease };
                earthworks_aiHeld = earthworks_aiHeld - [_unit];
            };
            if (_unit != leader _unit) then { _unit doFollow leader _unit };
        };
    };
    if (!_me) exitWith {};
    // light again as soon as there is a floor below him: far away from here nothing of the hideout was loaded
    [{
        params ["_unit", "_pos", "", "", "", "", "_t"];
        time > _t + 0.35 && {time > _t + 3 || {isTouchingGround _unit && {abs ((getPosASL _unit)#2 - _pos#2) < 0.3}}}
    }, {
        params ["_unit", "_pos", "_dir", "", "_name"];
        if (alive _unit && {(getPosASL _unit) distance2D _pos > 0.8 || {abs ((getPosASL _unit)#2 - _pos#2) > 0.3}} && {isNull objectParent _unit}) then {
            _unit setVelocity [0, 0, 0]; _unit setPosASL _pos;
        };
        "earthworks_deploy" cutText ["", "BLACK IN", 0.6, true];
        if (_unit distance2D _pos < 3) then { [_name] call earthworks_fnc_notify };
    }, [_unit, _pos, _dir, _in, _name, _me, time]] call CBA_fnc_waitUntilAndExecute;
}, [_unit, _pos, _dir, _in, _name, _me], 0.4] call CBA_fnc_waitAndExecute;
