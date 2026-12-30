/*
 * earthworks_fnc_trenchFoot
 * All the ground a trench piece needs in world space: its corridors, its rooms and the way to the
 * middle of the nodes at its ends, where the hub will be. A way out into the tunnels (an 8th value in rooms[]) needs none of
 * its own: its earth wall fits into the space that is left between two pieces.
 * Params: [piece name, origin ASL, heading, up]   Returns: corridors, see earthworks_fnc_worldCorridors
 */
params ["_name", "_pos", "_dir", "_up"];
private _piece = earthworks_pieces get _name;
private _strips = (_piece get "corridor") + ((_piece get "rooms") select { (_x param [7, 0]) == 0 });
{
    _x params ["_cx", "_cy", "_cd"];
    _strips pushBack [_cx, _cy, _cx + earthworks_arm * sin _cd, _cy + earthworks_arm * cos _cd, earthworks_arm, _piece get "depth", (_piece get "levels")#_forEachIndex];
} forEach (_piece get "connectors");
[[_pos, ([_dir, _up] call earthworks_fnc_basis)#1, _up], _strips] call earthworks_fnc_worldCorridors
