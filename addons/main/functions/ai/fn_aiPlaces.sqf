/*
 * earthworks_fnc_aiPlaces  (every machine) - all standing places in the dug trenches, away from the crossings
 * Kept as long as the net (earthworks_fnc_aiGraph). Returns: [[place ASL, heading over the edge, nearest point of the net, slot in sandbags?], ...]
 */
(call earthworks_fnc_aiGraph) params ["_pos", "", "", "", "", "_parts"];
if (earthworks_aiSpots isNotEqualTo []) exitWith { earthworks_aiSpots };
{
    _x params ["_site", "_first", "_last"];
    if (isNull _site) then { continue };
    // (a section never moves, but the editor may use the object again)
    private _pose = (_site getVariable "earthworks_pose") + [_site getVariable ["earthworks_par", []], _site getVariable ["earthworks_bank", []], _site getVariable ["earthworks_bridge", false]];
    (_site getVariable ["earthworks_spots", [[], []]]) params ["_was", "_list"];
    if (_was isNotEqualTo _pose) then {
        // not where the walls of the crossings begin
        private _ends = ((earthworks_pieces get ((earthworks_defs get (_site getVariable "earthworks_def")) get "piece")) get "ends") apply { _x select [0, 2] };
        private _b = [_pose#1, _pose#2] call earthworks_fnc_basis;
        _ends = _ends apply { [_pose#0, _b, [_x#0, _x#1, 0]] call earthworks_fnc_toWorld };
        _list = ([[_site]] call earthworks_fnc_manSpots) select { private _p = _x#0; _ends findIf { _x distance2D _p < 0.95 } < 0 };
        _list = _list apply { [_x#0, _x#1, _x#3] };
        _site setVariable ["earthworks_spots", [_pose, _list]];
    };
    {
        _x params ["_p", "_h", "_slot"];
        private _i = _first; private _m = 1e9;
        for "_k" from _first to _last do { private _d = (_pos#_k) distance2D _p; if (_d < _m) then { _m = _d; _i = _k } };
        earthworks_aiSpots pushBack [_p, _h, _i, _slot];
    } forEach _list;
} forEach _parts;
earthworks_aiSpots
