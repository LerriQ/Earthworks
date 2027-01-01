/*
 * earthworks_fnc_plantSite  (client) - all bushes of a structure, on the ground or on the bank they stand on
 * Params: [definition, origin ASL, heading, up, site (objNull = preview)]   Returns: [[object, size, height of its middle, position ASL], ...]
 */
params ["_def", "_pos", "_dir", "_up", ["_root", objNull]];
private _basis = [_dir, _up] call earthworks_fnc_basis;
(_def get "plants") apply {
    _x params ["_right", "_ahead", "_high"];
    private _p = [_pos, _basis, [_right, _ahead, 0]] call earthworks_fnc_toWorld;
    private _hit = lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.9], _p vectorAdd [0, 0, -0.9], objNull, objNull, true, 1, "ROADWAY", "NONE"];
    if (_hit isNotEqualTo []) then { _p = _hit#0#0 };
    _p = _p vectorAdd [0, 0, -0.04];
    private _made = [_p, _high] call earthworks_fnc_plant;
    if (!isNull _root) then { (_made#0) setVariable ["earthworks_root", _root] };
    _made + [_p]
}
