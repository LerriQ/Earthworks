/*
 * earthworks_fnc_srvPart  (server) - creates one part of a finished structure
 * Params: [root, layout entry]   Returns: object
 */
params ["_root", "_entry"];
_entry params ["_i", "_class", "_wp", "_fwd", "_up"];
// created in place: physics objects that start on top of each other are flung away or explode
private _o = createVehicle [_class, ASLToAGL _wp, [], 0, "CAN_COLLIDE"];
_o allowDamage false;
[{ if (!isNull _this) then { _this allowDamage true } }, _o, 1.5] call CBA_fnc_waitAndExecute;
_o setVectorDirAndUp [_fwd, _up];
_o setPosWorld _wp;
if (_o isKindOf "StaticWeapon") then { [_o] call earthworks_fnc_anchor };
private _cfg = configOf _o;
// loose props would topple over or be pushed around; buildings, weapons and depots stay simulated
private _live = _o isKindOf "StaticWeapon" || {getText (_cfg >> "simulation") == "house"}
    || {getNumber (_cfg >> "transportRepair") > 0} || {getNumber (_cfg >> "transportAmmo") > 0};
if (!_live) then { _o enableSimulationGlobal false };
if (_o isKindOf "ReammoBox_F") then {
    clearWeaponCargoGlobal _o; clearMagazineCargoGlobal _o; clearItemCargoGlobal _o; clearBackpackCargoGlobal _o;
};
private _parts = _root getVariable "earthworks_parts";
_parts set [_i, _o];
_root setVariable ["earthworks_parts", _parts, true];
_o
