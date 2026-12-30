/*
 * earthworks_fnc_edenSet  (editor) - gives an editor object a pose
 * The editor turns things on the spot first and tilts them about the axes of the world afterwards (measured).
 * Params: [object, position (ASL, of the model's origin), heading, up]
 */
params ["_e", "_pos", "_dir", "_up"];
private _f = ([_dir, _up] call earthworks_fnc_basis)#1;
if (vectorMagnitude (_f vectorDiff vectorDir _e) > 0.002 || {vectorMagnitude (_up vectorDiff vectorUp _e) > 0.002}) then {
    private _ry = -asin (_up#0); private _rx = (_up#1) atan2 (_up#2);
    private _y = (cos _rx) * (_f#1) - (sin _rx) * (_f#2); private _z = (sin _rx) * (_f#1) + (cos _rx) * (_f#2);
    private _x0 = (cos _ry) * (_f#0) + (sin _ry) * _z;
    _e set3DENAttribute ["rotation", [_rx, _ry, ((_x0 atan2 _y) + 360) mod 360]];
};
// twice: what the editor calls the position is not always the origin of the model
for "_i" from 1 to 2 do {
    private _off = _pos vectorDiff getPosWorld _e;
    if (vectorMagnitude _off < 0.004) exitWith {};
    private _at = (getPosASL _e) vectorAdd _off;
    _e set3DENAttribute ["position", [_at#0, _at#1, (_at#2) - getTerrainHeightASL _at]];
};