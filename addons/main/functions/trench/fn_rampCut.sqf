/*
 * earthworks_fnc_rampCut  (server, or the editor) - does the flat ground in front of a ramp lie over another trench?
 * It reaches 2.8 m to both sides and 2.6 m forward, further than a trench has to keep away from the ramp itself. Then a model
 * without that corner is taken (gen_models.cut_ramps): the bank of the other trench covers the place.
 * Params: [[origin ASL, heading, up]]   Returns: 0 = nothing in the way, else the sum of 1 (far right), 2 (far left), 4 (far middle)
 */
params ["_pose"];
_pose params ["_pos", "_dir"];
private _near = [];
{
    if (!isNull _x && {(_x getVariable ["earthworks_links", -1]) isEqualType []} && {_x getVariable ["earthworks_open", false]} && {_x distance2D _pos < 16}) then {
        private _open = _x getVariable "earthworks_sky";         // what is open to the sky, with the crossings at both ends (it never moves)
        if (isNil "_open") then {
            private _piece = earthworks_pieces get ((earthworks_defs get (_x getVariable "earthworks_def")) get "piece");
            (_x getVariable "earthworks_pose") params ["_op", "_od", "_ou"];
            private _strips = +(_piece get "corridor");
            {
                _x params ["_cx", "_cy", "_cd"];
                if (((_piece get "levels")#_forEachIndex) == 0) then { _strips pushBack [_cx, _cy, _cx + earthworks_arm * sin _cd, _cy + earthworks_arm * cos _cd, earthworks_arm, _piece get "depth"] };
            } forEach (_piece get "connectors");
            _open = if (_strips isEqualTo []) then { [] } else { [[_op, ([_od, _ou] call earthworks_fnc_basis)#1, _ou], _strips] call earthworks_fnc_worldCorridors };
            _x setVariable ["earthworks_sky", _open];
        };
        _near append _open;
    };
} forEach earthworks_sites;
if (_near isEqualTo []) exitWith { 0 };
private _cut = 0;
{
    _x params ["_bit", "_xs"];
    private _hit = _xs findIf {
        private _r = _x;
        [3.9, 4.5, 5.1] findIf {
            ([(_pos#0) + _r * cos _dir + _x * sin _dir, (_pos#1) - _r * sin _dir + _x * cos _dir, _near] call earthworks_fnc_corridorDist) < 0.2
        } >= 0
    } >= 0;
    if (_hit) then { _cut = _cut + _bit };
} forEach [[1, [1.3, 2.1, 2.8]], [2, [-1.3, -2.1, -2.8]], [4, [-1, 0, 1]]];
_cut
