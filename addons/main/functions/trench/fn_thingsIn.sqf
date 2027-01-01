/*
 * earthworks_fnc_thingsIn  (server) - what stands or lies in the hole of a trench that is about to be filled in: vehicles, crates,
 * dead bodies, dropped weapons. (Living people: earthworks_fnc_aiTrench, earthworks_fnc_fallen and the game itself)
 * What somebody has buried below the floor on purpose is left alone. Params: [position ASL, radius]
 */
params ["_pos", "_radius"];
(nearestObjects [ASLToAGL _pos, ["LandVehicle", "Air", "Ship", "ReammoBox_F", "WeaponHolder", "WeaponHolderSimulated", "CAManBase"], _radius, true]) select {
    isNull attachedTo _x && {isNull objectParent _x} && {!(_x isKindOf "CAManBase") || {!alive _x}} && {
        private _p = getPosASL _x;
        (_p#2) < (_p call earthworks_fnc_origHeight) - 0.25 && {(_p#2) > (getTerrainHeightASL _p) - 0.25}
    }
}
