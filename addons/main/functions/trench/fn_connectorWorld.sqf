/*
 * earthworks_fnc_connectorWorld
 * World data of one end of a placed trench: its connectors, then its ways out into tunnels. Params: [root, index]
 * Returns: [position ASL, outward heading]
 */
params ["_root", "_idx"];
(_root getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
private _piece = earthworks_pieces get ((earthworks_defs get (_root getVariable "earthworks_def")) get "piece");
((_piece get "ends") select _idx) params ["_cx", "_cy", "_cd"];
[[_pos, [_dir, _up] call earthworks_fnc_basis, [_cx, _cy, 0]] call earthworks_fnc_toWorld, (_dir + _cd) mod 360]
