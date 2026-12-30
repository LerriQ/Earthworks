/*
 * earthworks_fnc_upLoad - what can be added to which section or corner (CfgEarthworks >> Upgrades, made by tools/gen_upgrades.py)
 * earthworks_ups: piece -> net, right, left (classes, "" = does not fit), turn (1: left is the right one turned round),
 * slotsR, slotsL [[x, y, heading], ...] = where soldiers stand to shoot, corners: sides [class between arm k and the next, ...]
 */
earthworks_ups = createHashMap;
{
    private _c = _x;
    private _d = createHashMapFromArray (["net", "right", "left"] apply { [_x, getText (_c >> _x)] });
    { _d set [_x, getArray (_c >> _x)] } forEach ["slotsR", "slotsL", "sides"];
    _d set ["turn", getNumber (_c >> "turn")];
    earthworks_ups set [configName _c, _d];
} forEach ("true" configClasses (configFile >> "CfgEarthworks" >> "Upgrades"));
