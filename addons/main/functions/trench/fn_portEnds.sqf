/*
 * earthworks_fnc_portEnds
 * The nodes of the ways out into the tunnels that a hideout has besides its connectors. They lie on the plane of the
 * hideout, not on the ground: the floor of the tunnel meets the one of the landing.
 * Params: [piece name, origin ASL, heading, up]
 * Returns: [[index of the end, node position ASL, objNull, heading from the node, base heading of the node], ...], like the ends of earthworks_fnc_trenchSpan
 */
params ["_name", "_pos", "_dir", "_up"];
private _piece = earthworks_pieces get _name;
private _first = count (_piece get "connectors");
private _basis = [_dir, _up] call earthworks_fnc_basis;
private _i = -1;
(_piece get "ports") apply {
    _x params ["_x0", "_y0", "_h"];
    _i = _i + 1;
    private _out = (_dir + _h + 720) mod 360;
    [_first + _i, [_pos, _basis, [_x0 + earthworks_arm * sin _h, _y0 + earthworks_arm * cos _h, 0]] call earthworks_fnc_toWorld, objNull, (_out + 180) mod 360, _out mod 30]
}
