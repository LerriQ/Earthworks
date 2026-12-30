/*
 * earthworks_fnc_edenUnpack  (editor) - turns a layout into the objects it consists of
 * They are ordinary objects of the game: the mission maker can move or delete parts, exchange the weapon and
 * put somebody in it. All of them come into a layer of their own, a click on it selects them together.
 * Params: [layout object]
 */
params ["_e"];
private _cfg = configOf _e;
private _def = earthworks_defs get getText (_cfg >> "earthworks_tpl");
if (isNil "_def") exitWith {};
private _p = getPosWorld _e; private _dir = getDir _e;
_p set [2, _p call earthworks_fnc_origHeight];
if ((_def get "type") == "upgrade") exitWith { [_e, _def get "up"] call earthworks_fnc_edenUpDrop };
private _make = [];         // [class, origin ASL, heading, up, simulated?, simple object?]
if ((_def get "link") > 0) exitWith { [_e, _p, _def get "link"] call earthworks_fnc_edenLink };
if ((_def get "type") == "trench") then {
    { _make pushBack [["earthworks_eden_" + (_x#4), getText (_cfg >> "earthworks_piece")] select ((_x#4) == ""), _x#0, _x#1, _x#2, true] } forEach ([_def get "piece", _p, _dir, 0, sideUnknown, false, _def get "run"] call earthworks_fnc_trenchPlan);
} else {
    private _side = [west, east, independent] select getNumber (_cfg >> "earthworks_tplSide");
    private _up = if ((_def get "align") == 0) then { [0, 0, 1] } else { [_p#0, _p#1, 2] call earthworks_fnc_groundNormal };
    private _basis = [_dir, _up] call earthworks_fnc_basis;
    {
        _x params ["_class", "_offset", "_pdir"];
        _class = [_class, _side] call earthworks_fnc_partClass;
        ([_class] call earthworks_fnc_classInfo) params ["_h"];
        private _c = configFile >> "CfgVehicles" >> _class;
        // (as in earthworks_fnc_srvPart: loose props would topple over)
        private _live = _class isKindOf "StaticWeapon" || {getText (_c >> "simulation") == "house"} || {getNumber (_c >> "transportAmmo") > 0} || {getNumber (_c >> "transportRepair") > 0};
        _make pushBack [_class, [_p, _basis, _offset vectorAdd [0, 0, _h]] call earthworks_fnc_toWorld, _dir + _pdir, _up, _live, false];
    } forEach (_def get "parts");
    {
        _x params ["_class", "_offset", "_pdir"];
        ([_class] call earthworks_fnc_classInfo) params ["_h"];
        _make pushBack [_class, [_p, _basis, _offset vectorAdd [0, 0, _h]] call earthworks_fnc_toWorld, _dir + _pdir, _up, false, true];
    } forEach (_def get "props");
};
[_e, _make, getText (_cfg >> "displayName")] call earthworks_fnc_edenMake;
