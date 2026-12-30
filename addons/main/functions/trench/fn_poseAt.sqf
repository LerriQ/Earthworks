/*
 * earthworks_fnc_poseAt
 * Pose of a trench piece whose connector sits exactly on a world point.
 * Params: [world point ASL, heading, near point (model), far point (model) or [], ground normal]
 * The far point is brought to ground level, so runs of trench follow the hillside.
 * Returns: [origin ASL, heading, up]
 */
params ["_c", "_dir", "_near", "_far", "_n"];
if (_far isNotEqualTo []) then {
    private _dx = _far#0 - _near#0; private _dy = _far#1 - _near#1;
    private _wx = _c#0 + _dx * cos _dir + _dy * sin _dir;
    private _wy = _c#1 - _dx * sin _dir + _dy * cos _dir;
    private _u = vectorNormalized [_wx - _c#0, _wy - _c#1, ([_wx, _wy] call earthworks_fnc_origHeight) - _c#2];
    _n = vectorNormalized (_n vectorDiff (_u vectorMultiply (_n vectorDotProduct _u)));
};
private _b = [_dir, _n] call earthworks_fnc_basis;
[[_c, _b, [-(_near#0), -(_near#1), 0]] call earthworks_fnc_toWorld, _dir, _n]
