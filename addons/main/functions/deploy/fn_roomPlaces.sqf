/*
 * earthworks_fnc_roomPlaces - the places in a hideout for the men of somebody who stands in it. The one next to him is his own.
 * Places in the trench outside do not count: on a slope they can be at the same height. Nor do those in tunnels.
 * Params: [position ASL of the leader]   Returns: [[position ASL, heading], ...], always in the same order
 */
params ["_at"];
private _c = earthworks_cellSize;
private _spots = ((ASLToAGL _at) nearObjects ["CBA_BuildingPos", 7]) select {
    (getPosASL _x) params ["_px", "_py", "_pz"];
    private _cell = earthworks_cells getOrDefault [[floor (_px / _c), floor (_py / _c)], [[], 0, [], []]];
    abs (_pz - (_at#2)) < 1.6 && {([_px, _py, (_cell param [3, []]) select { count _x < 8 }] call earthworks_fnc_corridorDist) < 0} && {([_px, _py, _cell#2] call earthworks_fnc_corridorDist) > 0}
};
_spots = _spots apply { [(getPosASL _x) distance2D _at, getPosASL _x, getDir _x] };
_spots sort true;
if (_spots isNotEqualTo []) then { _spots deleteAt 0 };
_spots = _spots apply { [_x#1, _x#2] };
_spots sort true;
_spots
