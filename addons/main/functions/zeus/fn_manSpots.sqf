/*
 * earthworks_fnc_manSpots - all places on the firing steps of some trench sections, 0.5 to 0.8 m apart
 * Behind sandbags only the slots count. Params: [sections]   Returns: [[position ASL, heading, section, slot?], ...]
 */
params ["_sites"];
private _out = [];
{
    private _root = _x;
    private _name = (earthworks_defs getOrDefault [_root getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["piece", ""];
    // [x, first y, last y, heading] on the model, along both walls
    private _rows = switch (true) do {
        case (_name == "covered" || {"straight" in _name} || {_name == "short"}): {
            private _half = ((earthworks_pieces get _name) get "connectors")#0#1;
            [[0.72, -_half, _half, 90], [-0.72, -_half, _half, 270]]
        };
        case (_name == "bay"): { [[1, -1.4, 1.4, 90], [0.72, -2.9, -2.4, 90], [0.72, 2.4, 2.9, 90], [-0.72, -2.9, 2.9, 270]] };
        case (_name == "gun"): { [[0.72, -2.9, -1.9, 90], [0.72, 1.9, 2.9, 90], [-0.72, -2.9, 2.9, 270]] };     // the platform is for the weapon
        case (_name == "foxhole"): { [[-0.45, 0.95, 0.95, 0], [0.45, 0.95, 0.95, 0]] };
        default { [] };
    };
    private _par = _root getVariable ["earthworks_par", [false, false]];
    if (_rows isNotEqualTo [] && {true in _par}) then {
        _rows = _rows select { !(_par select ([1, 0] select ((_x#0) > 0))) };
        private _up = earthworks_ups getOrDefault [_name, createHashMap];
        { if (_x) then { _rows append ((_up getOrDefault [["slotsR", "slotsL"] select _forEachIndex, []]) apply { [_x#0, _x#1, _x#1, _x#2, true] }) } } forEach _par;
    };
    // nobody shoots over a bank of earth, or from below a bridge
    private _bank = _root getVariable ["earthworks_bank", [false, false]];
    if (true in _bank) then { _rows = _rows select { !(_bank select ([1, 0] select ((_x#0) > 0))) } };
    if (_root getVariable ["earthworks_bridge", false]) then { _rows = [] };
    if (_rows isEqualTo []) then { continue };
    (_root getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
    private _basis = [_dir, _up] call earthworks_fnc_basis;
    {
        _x params ["_px", "_y0", "_y1", "_h", ["_slot", false]];
        private _n = ceil ((_y1 - _y0) / 0.8);
        for "_i" from 0 to _n do {
            private _p = [_pos, _basis, [_px, _y0 + (_y1 - _y0) * _i / (_n max 1), -1.03]] call earthworks_fnc_toWorld;
            _out pushBack [_p, (_dir + _h) mod 360, _root, _slot];
        };
    } forEach _rows;
} forEach _sites;
_out