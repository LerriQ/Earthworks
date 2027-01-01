/*
 * earthworks_fnc_upLoad - what can be added to which section or corner (CfgEarthworks >> Upgrades, made by tools/gen_upgrades.py)
 * earthworks_ups: piece -> net, right, left (classes, "" = does not fit), turn (1: left is the right one turned round),
 * bankR, bankL: the banks of earth, bridge: planks for vehicles (both from 3.6)
 * slotsR, slotsL [[x, y, heading], ...] = where soldiers stand to shoot, corners: sides and banks [class between arm k and the next, ...]
 */
earthworks_ups = createHashMap;
{
    private _c = _x;
    private _d = createHashMapFromArray (["net", "right", "left", "bankR", "bankL", "bridge"] apply { [_x, getText (_c >> _x)] });
    { _d set [_x, getArray (_c >> _x)] } forEach ["slotsR", "slotsL", "sides", "banks"];
    _d set ["turn", getNumber (_c >> "turn")];
    earthworks_ups set [configName _c, _d];
} forEach ("true" configClasses (configFile >> "CfgEarthworks" >> "Upgrades"));
