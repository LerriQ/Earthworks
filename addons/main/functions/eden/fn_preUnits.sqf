/*
 * earthworks_fnc_preUnits  (server, right after earthworks_fnc_preStart) - who and what was placed in the trenches
 * Soldiers stand on the floor and keep their posts, weapons are anchored so that they do not slide.
 */
private _c = earthworks_cellSize;
private _in = {         // params: position ASL. In a corridor (1), below ground in a room (2) or neither (0)?
    private _cell = earthworks_cells getOrDefault [[floor (_this#0 / _c), floor (_this#1 / _c)], []];
    if (_cell isEqualTo []) exitWith { 0 };
    if (([_this#0, _this#1, _cell#2] call earthworks_fnc_corridorDist) < 0.1) exitWith { 1 };
    [0, 2] select ((_this call earthworks_fnc_origHeight) - (_this#2) > 1 && {([_this#0, _this#1, _cell param [3, []]] call earthworks_fnc_corridorDist) < 0.1})
};
{
    private _unit = _x;
    if (local _unit && {alive _unit} && {isNull objectParent _unit} && {isNull attachedTo _unit}) then {
        private _p = getPosASL _unit;
        private _where = _p call _in;
        if (_where == 0) then { continue };
        // sometimes he was there before the trench and hovers over it, sometimes he stands in its floor
        private _hit = [_p vectorAdd [0, 0, 0.8], 3.2, _unit] call earthworks_fnc_floorBelow;
        if (_hit isEqualTo []) then { continue };
        _p set [2, (_hit#0) + 0.02];
        private _slots = if (_where != 1 || {isPlayer _unit}) then { [] } else {
            ((call earthworks_fnc_aiPlaces) select { (_x#3) && {(_x#0) distance2D _p < 1.1} }) apply { [(_x#0) distance2D _p, _x] }
        };
        _slots sort true;
        if (_slots isNotEqualTo []) then {
            private _s = _slots#0#1;
            if (allUnits findIf { _x != _unit && {_x distance2D (_s#0) < 0.6} } < 0) then { _p = +(_s#0); _unit setDir (_s#1) };
        };
        _unit setPosASL _p;
        if (!isPlayer _unit && {!(_unit getVariable ["earthworks_noPost", false])} && {(_p call earthworks_fnc_origHeight) - (_p#2) > 0.6}) then { [_unit] call earthworks_fnc_aiPost };
    };
} forEach allUnits;
{
    if (local _x && {isNull attachedTo _x} && {((getPosASL _x) call _in) > 0}) then { [_x] call earthworks_fnc_anchor };
} forEach (entities [["StaticWeapon"], [], true, false]);
call earthworks_fnc_preVehicles;