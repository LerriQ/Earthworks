/*
 * earthworks_fnc_liftThings  (where they are local, event) - a trench was filled in a bit: what was in it comes up with the ground
 * Otherwise vehicles would stay in the earth, and crates, bodies and weapons would be lost. Params: [objects, see earthworks_fnc_thingsIn]
 */
params ["_things"];
{
    if (isNull _x || {!local _x} || {!isNull attachedTo _x}) then { continue };
    private _p = getPosASL _x;
    private _cell = earthworks_cells getOrDefault [[floor ((_p#0) / earthworks_cellSize), floor ((_p#1) / earthworks_cellSize)], []];
    private _ground = _p call earthworks_fnc_origHeight;
    if (_cell isNotEqualTo []) then {
        // in a hideout or tunnel that is still there
        if (_ground - (_p#2) > 1 && {([_p#0, _p#1, _cell param [3, []]] call earthworks_fnc_corridorDist) < 0.1}) then { _ground = -1e6 } else {
            // or the trench is only half filled in: the bare ground in it
            if (([_p#0, _p#1, _cell#2] call earthworks_fnc_corridorDist) < 0.1) then { _ground = getTerrainHeightASL _p };
        };
    };
    if (_p#2 > _ground - 0.1) then { continue };
    if (_x isKindOf "AllVehicles" && {!(_x isKindOf "CAManBase")}) then { _x setVectorUp surfaceNormal _p };
    _x setPosASL [_p#0, _p#1, _ground + 0.05];
    _x setVelocity [0, 0, -0.1];           // (a vehicle that was at rest would hang there)
} forEach _things;
