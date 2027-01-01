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
[primaryWeapon _unit, primaryWeaponMagazine _unit, [earthworks_set_ammoRifle, earthworks_set_ammoMG] select (getNumber (configFile >> "CfgMagazines" >> ((primaryWeaponMagazine _unit) param [0, ""]) >> "count") > 60)] call _fill;
[handgunWeapon _unit, handgunMagazine _unit, earthworks_set_ammoPistol] call _fill;
[secondaryWeapon _unit, secondaryWeaponMagazine _unit, earthworks_set_ammoLauncher] call _fill;
{
    _x params ["_mag", "_want"];
    private _have = { _x == _mag } count (magazines _unit);
    for "_i" from _have to (_want - 1) do {
        if !(_unit canAdd _mag) exitWith {};
        _unit addMagazine _mag;
        _given = _given + 1;
    };
} forEach [["HandGrenade", earthworks_set_ammoFrag], ["SmokeShell", earthworks_set_ammoSmoke]];
// what the settings add: "class : number, ..."
private _more = 0;
{
    (_x splitString ":=") params [["_item", ""], ["_want", "1"]];
    _item = trim _item;
    private _mag = isClass (configFile >> "CfgMagazines" >> _item);
    if (_item == "" || {!_mag && {!isClass (configFile >> "CfgWeapons" >> _item)}}) then { continue };
    private _have = { _x == _item } count (if (_mag) then { magazines _unit } else { items _unit });
    for "_i" from _have to (round parseNumber _want - 1) do {
        if !(_unit canAdd _item) exitWith {};
        if (_mag) then { _unit addMagazine _item } else { _unit addItem _item };
        _more = _more + 1;
    };
} forEach (earthworks_set_ammoMore splitString ",;");
[[if (_more == 0) then { format ["Picked up %1 magazines", _given] } else { format ["Picked up %1 magazines and %2 other items", _given, _more] }, "You are already fully stocked"] select (_given + _more == 0)] call earthworks_fnc_notify;
