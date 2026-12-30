/*
 * earthworks_fnc_aiClose  (where the unit is local) - is there an enemy in front of a soldier in or on his way through a trench?
 * While he is led (earthworks_fnc_aiLead) he can neither aim nor shoot: men who stormed a trench walked past its defenders.
 * So whoever sees an enemy near by stands, or stops, and fights first. His orders wait.
 * Params: [unit, position ASL, in a trench?, is he being led?]   Returns: he fights now
 */
params ["_unit", "_p", "_in", "_led"];
private _t = time;
(_unit getVariable ["earthworks_aiClose", [0, 0, 0]]) params ["_next", "_till", "_since"];
if (_t < _next) exitWith { _t < _till };
private _fights = _t < _till;
private _off = captive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])} || {currentWeapon _unit == ""} || {unitCombatMode _unit in ["BLUE", "GREEN"]}
    || {combatBehaviour _unit == "CARELESS"} || {(["TARGET", "AUTOTARGET"] findIf { !(_unit checkAIFeature _x) }) >= 0};
if (_off) exitWith { _unit setVariable ["earthworks_aiClose", [_t + 2, 0, 0]]; false };
// outside he does not stay for good: some seconds of fire, then on
if (!_in && {_fights} && {_t - _since > 6}) exitWith { _unit setVariable ["earthworks_aiClose", [_t + 3.5, 0, 0]]; false };
private _side = side group _unit;
private _foes = ((ASLToAGL _p) nearEntities ["CAManBase", [70, 40] select _in]) select {
    alive _x && {_x != _unit} && {(side group _x) getFriend _side < 0.6} && {side group _x != civilian} && {!captive _x} && {lifeState _x != "INCAPACITATED"}
};
private _foe = objNull;
if (_foes isNotEqualTo []) then {
    _foes = _foes apply { [_x distance _unit, _x] };
    private _ds = _foes apply { _x#0 }; _ds sort true;
    private _eye = eyePos _unit; private _dir = getDir _unit;
    {
        private _d = _x; private _man = (_foes#(_foes findIf { _x#0 == _d }))#1;
        // he hears who is next to him, and sees who is in front of him
        private _off = abs (((_unit getDir _man) - _dir + 540) mod 360 - 180);
        if (_d < 7 || {_off < 75} || {_unit knowsAbout _man > 1.5}) then {
            if ([eyePos _man, aimPos _man] findIf { (lineIntersectsSurfaces [_eye, _x, _unit, _man, true, 1, "VIEW", "FIRE"]) isEqualTo [] } >= 0) then { _foe = _man };
        };
        if (!isNull _foe) exitWith {};
    } forEach (_ds select [0, 4]);
};
if (isNull _foe) exitWith {
    _unit setVariable ["earthworks_aiClose", [_t + 0.4 + random 0.2, _till, _since]];
    _fights
};
_unit reveal [_foe, 4];
if (!_fights) then { _since = _t };
if (_unit getVariable ["earthworks_aiFoe", objNull] != _foe) then { _unit setVariable ["earthworks_aiFoe", _foe]; _unit doTarget _foe };
_unit setVariable ["earthworks_aiClose", [_t + 0.5 + random 0.3, _t + 2, _since]];
true
