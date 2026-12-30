/*
 * earthworks_fnc_worldCorridors
 * Converts model-space strips [x1, y1, x2, y2, halfWidth, depth] to world space
 * [ax, ay, dx, dy, lengthSqr, halfWidth, depth]. Strips of tunnels have a 1 at the end of both.
 * Params: [object or [posWorld, dir, up], strips]
 */
params ["_obj", "_list"];
private _p = [0, 0, 0]; private _r = [1, 0, 0]; private _d = [0, 1, 0];
if (_obj isEqualType objNull) then {
    _p = _obj modelToWorldWorld [0, 0, 0];
    _d = vectorDir _obj;
    _r = _d vectorCrossProduct (vectorUp _obj);
} else {
    _p = _obj#0;
    _d = _obj#1;
    _r = _d vectorCrossProduct (_obj#2);
};
private _toWorld = { _p vectorAdd (_r vectorMultiply (_this#0)) vectorAdd (_d vectorMultiply (_this#1)) };
_list apply {
    _x params ["_x1", "_y1", "_x2", "_y2", "_h", ["_depth", 0], ["_tunnel", 0]];
    private _a = [_x1, _y1] call _toWorld;
    private _b = [_x2, _y2] call _toWorld;
    private _dx = _b#0 - _a#0; private _dy = _b#1 - _a#1;
    [_a#0, _a#1, _dx, _dy, (_dx * _dx + _dy * _dy) max 1e-4, _h, _depth] + ([[], [1]] select _tunnel)
}
