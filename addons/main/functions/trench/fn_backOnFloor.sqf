/*
 * earthworks_fnc_backOnFloor  (where the unit is local) - brings people in a trench back onto its floor
 * 1. Whoever jumps in and hits the far wall stays in free fall: the engine keeps pushing him against the wall
 *    (measured: he hangs there or stands in the falling pose for seconds). Stop him, so that he lands.
 * 2. Whoever got below the floor. The terrain under a trench is only a little deeper than its floor, there the
 *    engine lifts people back up. Next to a hideout or a pit it is up to 1.3 m deeper: nobody gets out by himself.
 * Params: [unit, metres below the original ground, open strips nearby]   Returns: was there something to do?
 */
params ["_unit", "_low", "_strips"];
if (_low < 0.25) exitWith { false };
(getPosASL _unit) params ["_px", "_py", "_pz"];
private _fall = (velocity _unit)#2;
if (_fall < -2.5 && {!isTouchingGround _unit} && {([_px, _py, _strips] call earthworks_fnc_corridorDist) < 0.4}) exitWith {
    // (still at the same height as last time: he hangs between the walls)
    private _hangs = abs (_pz - (_unit getVariable ["earthworks_fallZ", 1e6])) < 0.1;
    _unit setVariable ["earthworks_fallZ", _pz];
    private _hit = [[_px, _py, _pz + 0.5], [0.9, 2.6] select _hangs, _unit] call earthworks_fnc_floorBelow;
    if (_hit isEqualTo []) then { _unit setVelocity [0, 0, _fall] } else {
        _unit setVelocity [0, 0, 0];
        _unit setPosASL [_px, _py, (_hit#0) + 0.02];
    };
    true
};
if (_low < 1.9) exitWith { false };
private _depths = [];
{ if (([_px, _py, [_x]] call earthworks_fnc_corridorDist) < 0.4) then { _depths pushBack (_x param [6, 9]) } } forEach _strips;
// (the first steps of a hideout still belong to the strip of the hub)
if (_depths isEqualTo [] || {_low < selectMin _depths + 0.6}) exitWith { false };
private _g = [_px, _py] call earthworks_fnc_origHeight;
private _hit = [[_px, _py, _g - 0.5], selectMin _depths, _unit] call earthworks_fnc_floorBelow;
if (_hit isEqualTo []) exitWith { false };
_unit setVelocity [0, 0, 0];
_unit setPosASL [_px, _py, (_hit#0) + 0.03];
true
