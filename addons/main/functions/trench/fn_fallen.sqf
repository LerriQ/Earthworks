/*
 * earthworks_fnc_fallen  (every machine with a screen, every frame) - the player got into the earth beside a trench or tunnel
 * The terrain is lower there than it looks, what people see and walk on is our ground. The game lifts somebody back onto it
 * by itself up to about 0.8 m. Whoever slides down a ladder quickly, is teleported or thrown gets deeper than that and
 * would fall into the hollow. And who drops into a trench right at its edge may end up in the wall: back into the trench.
 * (Soldiers of the AI: earthworks_fnc_aiTrench)
 */
private _unit = call CBA_fnc_currentUnit;
(getPosASL _unit) params ["_px", "_py", "_pz"];
private _was = earthworks_fallenZ; earthworks_fallenZ = _pz;
private _cell = earthworks_cells getOrDefault [[floor (_px / earthworks_cellSize), floor (_py / earthworks_cellSize)], []];
if (_cell isEqualTo []) exitWith {};
private _g = [_px, _py] call earthworks_fnc_origHeight;
private _low = _g - _pz;
if (_low < 0.6 || {!local _unit} || {!alive _unit} || {!isNull objectParent _unit} || {!isNull attachedTo _unit}) exitWith {};
// on a ladder: only on the way down. (Its lowest step may lie a bit below the ground, people have to get on there)
private _ladder = "ladder" in toLowerANSI animationState _unit;
if (_ladder && {_low < 1.1} && {_pz > _was - 0.004}) exitWith {};
// our ground above him?
private _over = lineIntersectsSurfaces [[_px, _py, _g + 0.75], [_px, _py, _pz + 0.4], _unit, objNull, true, 6, "ROADWAY", "NONE"];
private _i = _over findIf { (_x#2) isKindOf "earthworks_model_base" };
if (_i < 0) exitWith {};
private _top = (_over#_i)#0#2;
// and no floor of a trench, tunnel or hideout below him?
private _floor = false;
if (!_ladder) then {
    private _under = lineIntersectsSurfaces [[_px, _py, _pz + 0.3], [_px, _py, _pz - 1.7], _unit, objNull, true, 6, "ROADWAY", "NONE"];
    _floor = _under findIf { (_x#2) isKindOf "earthworks_model_base" } >= 0;
};
if (_floor) exitWith {
    // under the bank of an open trench: he stands in the wall. (With his back to it he is up to 0.02 m inside)
    private _strips = _cell#2;
    if (_strips isEqualTo [] || {(_over#_i)#2 isKindOf "earthworks_tile_base"} || {_low > 1.7}) exitWith {};
    private _d = [_px, _py, _strips] call earthworks_fnc_corridorDist;
    if (_d < 0.08 || {_d > 0.8}) exitWith {};
    private _dx = ([_px + 0.05, _py, _strips] call earthworks_fnc_corridorDist) - ([_px - 0.05, _py, _strips] call earthworks_fnc_corridorDist);
    private _dy = ([_px, _py + 0.05, _strips] call earthworks_fnc_corridorDist) - ([_px, _py - 0.05, _strips] call earthworks_fnc_corridorDist);
    private _l = sqrt (_dx * _dx + _dy * _dy);
    if (_l < 0.02) exitWith {};
    private _to = [_px - (_d + 0.12) * _dx / _l, _py - (_d + 0.12) * _dy / _l, _pz + 0.4];
    private _f = [_to, 1, _unit] call earthworks_fnc_floorBelow;
    if (_f isNotEqualTo []) then { _unit setPosASL [_to#0, _to#1, _f#0] };
};
if (_low < 1.1 && !_ladder) exitWith {};         // (up to there the game does it)
if (_ladder) then { _unit switchMove (["AmovPercMstpSnonWnonDnon", "AmovPercMstpSlowWrflDnon"] select (primaryWeapon _unit != "" && {currentWeapon _unit == primaryWeapon _unit})) };
_unit setVelocity [0, 0, 0];
_unit setPosASL [_px, _py, _top + 0.03];
earthworks_fallenZ = _g;
