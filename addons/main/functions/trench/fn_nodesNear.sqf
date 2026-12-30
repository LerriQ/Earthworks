/*
 * earthworks_fnc_nodesNear
 * Trench nodes of a side (or of nobody: placed in the editor) near a position, nearest first. Params: [position, radius, side,
 * levels: [0] = trenches, [1] = tunnels, [0, 1] = both]
 * Returns: [[metres, node], ...]
 */
params ["_pos", "_radius", "_side", ["_levels", [0]]];
private _out = [];
{
    if (!isNull _x && {_x distance2D _pos <= _radius + 0.1}) then {
        (_x getVariable ["earthworks_node", [[0, 0, 0], 0, sideUnknown]]) params ["_np", "", "_ns", ["_level", 0]];
        private _d = _np distance2D _pos;
        if (_d <= _radius && {_level in _levels} && {_ns in [_side, sideUnknown]}) then { _out pushBack [_d, _forEachIndex] };
    };
} forEach earthworks_nodes;
_out sort true;
_out apply { [_x#0, earthworks_nodes select (_x#1)] }
