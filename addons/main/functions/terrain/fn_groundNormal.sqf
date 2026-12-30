/*
 * earthworks_fnc_groundNormal
 * Average normal of the original ground around a point. Params: [x, y, radius]
 */
params ["_x0", "_y0", ["_r", 1.5]];
vectorNormalized [
    (([_x0 - _r, _y0] call earthworks_fnc_origHeight) - ([_x0 + _r, _y0] call earthworks_fnc_origHeight)) / (2 * _r),
    (([_x0, _y0 - _r] call earthworks_fnc_origHeight) - ([_x0, _y0 + _r] call earthworks_fnc_origHeight)) / (2 * _r),
    1
]
