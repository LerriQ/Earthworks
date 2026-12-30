/*
 * earthworks_fnc_blastBoom - something exploded (event handler "Explode" of the projectile)
 * Fired shells exist on every machine, but only one of the copies does the damage. That machine tells
 * the owners of men near a trench where it was; the message arrives just before the damage. The
 * harmless copies are noted as well, as a second best in case a message is late.
 * Params: [projectile, position ASL]
 */
params ["_shot", "_pos"];
private _ammo = typeOf _shot;
private _c = earthworks_cellSize;
private _men = [];
{
    (getPosASL _x) params ["_px", "_py"];
    if ([floor (_px / _c), floor (_py / _c)] in earthworks_cells) then { _men append crew _x };
} forEach ((ASLToAGL _pos) nearEntities [["CAManBase", "StaticWeapon"], _ammo call earthworks_fnc_blastReach]);
if (_men isEqualTo []) exitWith {};
private _real = _shot getShotInfo 5;
[_ammo, _pos, _men, !_real] call earthworks_fnc_blastNote;
private _far = _men select { !local _x };
if (_real && {_far isNotEqualTo []}) then {
    // CBA sends targeted events of a client through a script on the server, there the damage would overtake them
    if (isServer) then { ["earthworks_blast", [_ammo, _pos, _far], _far] call CBA_fnc_targetEvent } else { ["earthworks_blast", [_ammo, _pos, _far]] call CBA_fnc_remoteEvent };
};