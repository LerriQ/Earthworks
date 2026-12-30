/*
 * earthworks_fnc_linkTunnel - the sections of one way below the ground: an entrance at either end that is a trench, tunnels between them
 * Params: [node A, node B, way (see earthworks_fnc_tunnelWays)]
 * Returns: like earthworks_fnc_linkRoute, [] = no section has that length
 */
params ["_na", "_nb", "_way"];
_way params ["", "_pts", "_ns", "_ea", "_eb"];
private _low = [_ea, _eb] apply { _x params ["_q", "_h", ["_n", objNull]]; if (isNull _n) then { [[_q#0, _q#1, _q call earthworks_fnc_origHeight], objNull, _h] } else { [_q, _n, _h] } };
private _mid = [_low#0, _low#1, [0, _pts, _ns], earthworks_tunnelLengths] call earthworks_fnc_linkRoute;
if (_mid isEqualTo []) exitWith { [] };
private _doors = [[_na, _ea], [_nb, _eb]] apply {
    _x params ["_n", "_e"];
    if (!isNull (_e param [2, objNull])) then { continueWith [] };        // below the ground already
    private _k = [[_na, _nb] find _n, 0] select (_n == _na);
    (_n getVariable "earthworks_node") params ["_p", "_base"];
    private _q = _low#_k#0; private _h = _e#1;
    (["tunnelentry", _p, _q, false] call earthworks_fnc_sectionPose) + [[[1, _p, _n, _h, _base], [0, _q, objNull, (_h + 180) mod 360, _h]], "TunnelEntrance"]
};
(([_doors#0] + _mid + [_doors#1]) select { _x isNotEqualTo [] })
