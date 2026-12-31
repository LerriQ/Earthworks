/*
 * earthworks_fnc_manRooms - places for soldiers below the ground: along the walls of tunnels and in hideouts
 * Params: [sections]   Returns: [[position ASL, heading, section], ...]
 */
params ["_sites"];
private _out = [];
{
    private _root = _x;
    private _piece = earthworks_pieces getOrDefault [(earthworks_defs getOrDefault [_root getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["piece", ""], createHashMap];
    private _rooms = _piece getOrDefault ["rooms", []];
    if (_rooms isEqualTo []) then { continue };
    private _list = _piece get "places";
    // a straight tunnel: one behind the other on alternate sides, nobody in the middle. They look towards its ends
    if (count (_rooms#0) > 6 && {_list isNotEqualTo []}) then {
        private _half = (_rooms#0#3) - 0.5; private _n = floor (2 * _half / 1.2) max 1;
        _list = [];
        for "_i" from 0 to _n do { private _y = -_half + 2 * _half * _i / _n; _list pushBack [[0.52, -0.52] select (_i % 2), _y, [180, 0] select (_y >= 0)] };
    };
    (_root getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
    private _basis = [_dir, _up] call earthworks_fnc_basis;
    { _x params ["_px", "_py", "_h", ["_z", -(_piece get "depth")]]; _out pushBack [[_pos, _basis, [_px, _py, _z + 0.06]] call earthworks_fnc_toWorld, (_dir + _h) mod 360, _root] } forEach _list;
} forEach _sites;
_out
