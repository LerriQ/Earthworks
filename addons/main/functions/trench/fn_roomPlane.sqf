/*
 * earthworks_fnc_roomPlane
 * The plane through a node that fits the ground over the rooms of a hideout best. The roof lies only a hand's breadth below
 * it, so ground that is lower than the plane counts four times.
 * Params: [node ASL, heading of the piece, node in the piece [x, y], rooms[], slope along y that is given (optional)]
 * Returns: up vector
 */
params ["_a", "_dir", "_node", "_rooms", ["_b", -99]];
private _given = _b > -99;
private _pts = [[_node#0, (_node#1) + 1.5], [(_node#0) - 0.8, (_node#1) + 2.4], [(_node#0) + 0.8, (_node#1) + 2.4]];
{
    _x params ["_x1", "_y1", "_x2", "_y2", "_h"];
    { _pts pushBack [_x1 + (_x2 - _x1) * _x, _y1 + (_y2 - _y1) * _x]; } forEach [0, 0.5, 1];
} forEach _rooms;
_pts = _pts apply {
    private _x0 = (_x#0) - (_node#0); private _y0 = (_x#1) - (_node#1);
    private _g = [(_a#0) + _x0 * cos _dir + _y0 * sin _dir, (_a#1) - _x0 * sin _dir + _y0 * cos _dir] call earthworks_fnc_origHeight;
    [_x0, _y0, _g - (_a#2), 1]
};
private _s = 0;
if (!_given) then { _b = 0 };
for "_i" from 0 to 3 do {
    private _xx = 0.5; private _yy = 0.5; private _xy = 0; private _xz = 0; private _yz = 0;
    {
        _x params ["_x0", "_y0", "_z0", "_w"];
        _xx = _xx + _w * _x0 * _x0; _yy = _yy + _w * _y0 * _y0; _xy = _xy + _w * _x0 * _y0;
        _xz = _xz + _w * _x0 * _z0; _yz = _yz + _w * _y0 * _z0;
    } forEach _pts;
    if (_given) then { _s = (_xz - _b * _xy) / _xx } else {
        private _det = _xx * _yy - _xy * _xy;
        _s = (_xz * _yy - _yz * _xy) / _det; _b = (_yz * _xx - _xz * _xy) / _det;
    };
    { _x set [3, [1, 4] select ((_x#2) < _s * (_x#0) + _b * (_x#1) - 0.03)] } forEach _pts;
};
vectorNormalized [-_s * cos _dir - _b * sin _dir, _s * sin _dir - _b * cos _dir, 1]
