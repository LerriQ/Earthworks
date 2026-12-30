/*
 * earthworks_fnc_deployFoes  (server) - are there enemies of this side near a hideout? Prisoners and unconscious men do not count.
 * Params: [site, side]
 */
params ["_root", "_side"];
if (earthworks_set_deployEnemy < 1) exitWith { false };
allUnits findIf {
    alive _x && {_x distance _root < earthworks_set_deployEnemy} && {!captive _x} && {lifeState _x != "INCAPACITATED"}
    && {(side group _x) getFriend _side < 0.6}
} >= 0
