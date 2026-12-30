/*
 * earthworks_fnc_rearm  (client) - tops up magazines for the carried weapons
 * Params: [unit]
 */
params ["_unit"];
private _given = 0;
private _fill = {
    params ["_weapon", "_loaded", "_want"];
    if (_weapon == "") exitWith {};
    private _mag = _loaded param [0, ""];
    if (_mag == "") then { _mag = (compatibleMagazines _weapon) param [0, ""] };
    if (_mag == "") exitWith {};
    private _have = { _x == _mag } count (magazines _unit);
    for "_i" from _have to (_want - 1) do {
        if !(_unit canAdd _mag) exitWith {};
        _unit addMagazine _mag;
        _given = _given + 1;
    };
};
[primaryWeapon _unit, primaryWeaponMagazine _unit, [7, 3] select (getNumber (configFile >> "CfgMagazines" >> ((primaryWeaponMagazine _unit) param [0, ""]) >> "count") > 60)] call _fill;
[handgunWeapon _unit, handgunMagazine _unit, 3] call _fill;
[secondaryWeapon _unit, secondaryWeaponMagazine _unit, 2] call _fill;
{
    _x params ["_mag", "_want"];
    private _have = { _x == _mag } count (magazines _unit);
    for "_i" from _have to (_want - 1) do {
        if !(_unit canAdd _mag) exitWith {};
        _unit addMagazine _mag;
        _given = _given + 1;
    };
} forEach [["HandGrenade", 2], ["SmokeShell", 2]];
[[format ["Picked up %1 magazines", _given], "You are already fully stocked"] select (_given == 0)] call earthworks_fnc_notify;
