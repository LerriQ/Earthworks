/*
 * earthworks_fnc_updateNode  (server)
 * Puts the right model on a node: a hub that fits the directions of its open sections, a ramp (or
 * an earth wall when there is no room for a ramp) behind a single one, nothing without any. Tunnels have hubs and
 * end walls of their own.
 * Everybody learns from earthworks_cap what stands there. Params: [node]
 */
params ["_node"];
if (isNull _node) exitWith {};
(_node getVariable "earthworks_node") params ["_np", "_base", "", ["_level", 0]];
private _arms = [_node, "earthworks_arms", []] call earthworks_fnc_nodeGet;
private _open = []; private _stage = 0;
{
    if (!isNull _x && {_x getVariable ["earthworks_open", false]}) then {
        _open pushBack _forEachIndex;
        _stage = _stage max (_x getVariable ["earthworks_stage", 0]);
    };
} forEach _arms;
(_node getVariable ["earthworks_capObj", [objNull, []]]) params ["_old", "_oldKey"];
if (!isNull _old && {_open isEqualTo _oldKey}) exitWith { [_old, _stage] call earthworks_fnc_digPiece };

private _kind = ""; private _pose = [];
if (count _open == 1) then {
    private _root = _arms select (_open#0);
    private _idx = (_root getVariable "earthworks_links") find _node;
    ([_root, _idx] call earthworks_fnc_connectorWorld) params ["_cp", "_cd"];
    // a way out needs a trench in front of it, and nothing planned or half built behind it
    if (_level == 0 && {count ((earthworks_pieces get ((earthworks_defs get (_root getVariable "earthworks_def")) get "piece")) get "connectors") > 1}) then {
        private _way = [[_cp#0, _cp#1, 4.2 * sin _cd, 4.2 * cos _cd, 17.64, 1]];
        if (earthworks_sites findIf {
            !isNull _x && {(_x getVariable ["earthworks_links", -1]) isEqualTo -1} && {!(_x getVariable ["earthworks_built", false])} && {
                private _sp = (_x getVariable "earthworks_pose")#0;
                ([_sp#0, _sp#1, _way] call earthworks_fnc_corridorDist) < 1
            }
        } < 0) then {
            private _n = [_cp#0 + 2.4 * sin _cd, _cp#1 + 2.4 * cos _cd, 1.8] call earthworks_fnc_groundNormal;
            _pose = [_cp, _cd, [0, 0], [0, 2.8], _n] call earthworks_fnc_poseAt;
            if ((["ramp", _pose#0, _pose#1, _pose#2, [[0, _np, _node, -1]], 38] call earthworks_fnc_trenchCheck) == "") then { _kind = "ramp" };
        };
    };
    if (_kind == "") then {
        _kind = ["end", "tunnelend"] select _level;
        _pose = [_cp, _cd, [0, 0], [], (_root getVariable "earthworks_pose")#2] call earthworks_fnc_poseAt;
    };
};
if (count _open > 1) then {
    (([earthworks_hubs, earthworks_tunnelHubs] select _level) get _open) params ["_hub", "_turn"];
    _kind = _hub;
    if (_level == 1) exitWith {
        // walls 2.7 m deep: a hub tilted against its sections would stand in their way. The middle between them
        private _sum = [0, 0, 0];
        { _sum = _sum vectorAdd (((_arms select _x) getVariable "earthworks_pose")#2) } forEach _open;
        _pose = [_np, (_base + 30 * _turn) mod 360, vectorNormalized _sum];
    };
    // plane through the node that fits the slopes of all its sections best
    private _n = [_np#0, _np#1, 1.5] call earthworks_fnc_groundNormal;
    private _w = 0.1;
    private _sxx = _w; private _syy = _w; private _sxy = 0;
    private _sxz = -_w * (_n#0) / (_n#2); private _syz = -_w * (_n#1) / (_n#2);
    {
        private _sx = sin (_base + 30 * _x); private _sy = cos (_base + 30 * _x);
        ((_arms select _x) getVariable "earthworks_pose") params ["", "_dir", "_up"];
        private _f = ([_dir, _up] call earthworks_fnc_basis)#1;
        private _run = (_f#0) * _sx + (_f#1) * _sy;     // signed, so that a section pointing here counts the other way round
        private _s = (_f#2) / _run;
        _sxx = _sxx + _sx * _sx; _syy = _syy + _sy * _sy; _sxy = _sxy + _sx * _sy;
        _sxz = _sxz + _sx * _s; _syz = _syz + _sy * _s;
    } forEach _open;
    private _det = _sxx * _syy - _sxy * _sxy;
    _pose = [_np, (_base + 30 * _turn) mod 360,
        vectorNormalized [(_syz * _sxy - _sxz * _syy) / _det, (_sxz * _sxy - _syz * _sxx) / _det, 1]];
};

private _new = objNull;
if (_kind != "") then {
    _new = [_kind, _pose] call earthworks_fnc_createPiece;
    [_new, true] call earthworks_fnc_clearGround;
    [_new, _stage] call earthworks_fnc_digPiece;
};
_node setVariable ["earthworks_capObj", [_new, _open]];
[_node, "earthworks_cap", [_kind, _pose]] call earthworks_fnc_nodeSet;
[_node] call earthworks_fnc_upCap;
if (!isNull _old) then {
    [_old, 0] call earthworks_fnc_digPiece;
    [_old, false] call earthworks_fnc_clearGround;
    // the new model has to arrive everywhere before the floor under somebody's feet goes away
    if (is3DEN) then { deleteVehicle _old } else { [{ deleteVehicle _this }, _old, [0.5, 0] select (_kind == "")] call CBA_fnc_waitAndExecute };
};
