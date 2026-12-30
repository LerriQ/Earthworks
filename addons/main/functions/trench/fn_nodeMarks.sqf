/*
 * earthworks_fnc_nodeMarks  (client, while placing)
 * Shows where a trench can go on: every node near the player with room for another section, with a
 * short line for each free direction. While a tunnel is placed also the tunnels that are there. Params: [piece name, side, node that is used right now]
 * Returns: [[position AGL, [[from, to], ...], chosen?], ...], drawn by earthworks_fnc_draw3D
 */
params ["_name", "_side", "_chosen"];
private _levels = (earthworks_pieces get _name) get "levels";
if (_levels isEqualTo []) exitWith { [] };
if ("below" in (earthworks_pieces get _name)) then { _levels = [0, 1] };
// (somebody who digs on from inside of a tunnel sees the marks in there)
private _me = getPosASL player;
private _up = [0.35, -1.6] select ((_me call earthworks_fnc_origHeight) - (_me#2) > 2.2);
(([_me, earthworks_set_reach + 12, _side, _levels] call earthworks_fnc_nodesNear) select [0, 40]) apply {
    private _node = _x#1;
    (_node getVariable "earthworks_node") params ["_np", "_base", "", ["_level", 0]];
    private _lines = ([_node] call earthworks_fnc_nodeFree) apply {
        private _h = _base + 30 * _x;
        private _pts = [0.45, 1.3] apply {
            private _q = [_np#0 + _x * sin _h, _np#1 + _x * cos _h];
            ASLToAGL [_q#0, _q#1, (_q call earthworks_fnc_origHeight) + _up]
        };
        _pts
    };
    if (_level == 1) then { {
        // half of the way to the next node, the other half comes from there
        if (!isNull _x) then {
            private _ns = ((_x getVariable ["earthworks_links", []]) - [_node, objNull]);
            if (_ns isNotEqualTo []) then {
                private _m = (_np vectorAdd (((_ns#0) getVariable ["earthworks_node", [_np]])#0)) vectorMultiply 0.5;
                _lines pushBack [ASLToAGL (_np vectorAdd [0, 0, _up]), ASLToAGL [_m#0, _m#1, (_m call earthworks_fnc_origHeight) + _up]];
            };
        };
    } forEach (_node getVariable ["earthworks_arms", []]) };
    [ASLToAGL (_np vectorAdd [0, 0, _up]), _lines, _node isEqualTo _chosen]
} select { (_x#1) isNotEqualTo [] }
