/*
 * earthworks_fnc_srvWork  (server) - one stroke of work
 * Params: [root, unit, direction (1 build, -1 dismantle), seconds, engineer?]
 *         unit traits are only certain where the unit is local, so the sender tells
 */
params ["_root", "_unit", "_sign", "_dt", ["_engineer", false]];
if (isNull _root || {!alive _unit} || {_unit distance2D _root > (_root getVariable ["earthworks_radius", 2]) + 9}) exitWith {};
private _def = earthworks_defs get (_root getVariable ["earthworks_def", ""]);
if (isNil "_def") exitWith {};
private _power = (_dt min 3) * earthworks_set_speed * ([1, earthworks_set_engineer] select _engineer);
private _p = _root getVariable ["earthworks_progress_srv", 0];

if (_sign > 0 && {_root getVariable ["earthworks_built_srv", false]}) exitWith {
    // repair
    private _parts = _root getVariable "earthworks_parts";
    {
        private _o = _parts select (_x#0);
        if (isNull _o || {!alive _o}) then {
            private _r = (_root getVariable ["earthworks_rebuild", 0]) + _power / 12;
            if (_r >= 1) then {
                if (!isNull _o) then { deleteVehicle _o };
                [_root, _x] call earthworks_fnc_srvPart;
                _r = 0;
            };
            _root setVariable ["earthworks_rebuild", _r];
        } else {
            if (damage _o > 0) then { _o setDamage (0 max (damage _o - _power / 15)) };
        };
    } forEach (_root getVariable ["earthworks_layout", []]);
};
if (_sign < 0 && {(_root getVariable "earthworks_parts") findIf { !isNull _x && {((crew _x) findIf { alive _x }) >= 0} } >= 0}) exitWith {
    ["earthworks_notify", ["Someone is using it", true], _unit] call CBA_fnc_targetEvent;
};
if (_sign < 0 && {_root getVariable ["earthworks_built", false]} && {(_def get "type") != "trench"}
    && {((_root nearEntities ["CAManBase", (_root getVariable "earthworks_radius") + 10]) findIf {
        alive _x && {_x distance2D _root < (_root getVariable "earthworks_radius")}
        && {(getPosASL _x)#2 - ((_root getVariable "earthworks_pose")#0#2) > 1.5}
    }) >= 0}) exitWith {
    ["earthworks_notify", ["Someone is on top of it", true], _unit] call CBA_fnc_targetEvent;
};
if (_sign < 0 && {(_def get "type") == "trench"} && {_root getVariable ["earthworks_built_srv", false]} && {([_root] call earthworks_fnc_upHas) isNotEqualTo []}) exitWith {
    ["earthworks_notify", ["Take down the net and the sandbags first", true], _unit] call CBA_fnc_targetEvent;
};
if (_sign < 0 && {(_def get "type") == "trench"} && {earthworks_sites findIf {
    !isNull _x && {(_x getVariable ["earthworks_links", -1]) isEqualTo -1} && {_x distance2D _root < (_root getVariable "earthworks_radius")} && {
        ((_x getVariable "earthworks_pose")#0) params ["_sx", "_sy", "_sz"];
        _sz < ([_sx, _sy] call earthworks_fnc_origHeight) - 0.5
    }
} >= 0}) exitWith {
    ["earthworks_notify", ["Remove what stands in the trench first", true], _unit] call CBA_fnc_targetEvent;
};
if (_sign < 0 && {(_def get "type") == "trench"}) then {
    // nobody gets buried in a hideout
    private _rooms = (earthworks_pieces get (_def get "piece")) get "rooms";
    private _obj = (_root getVariable "earthworks_parts") param [0, objNull];
    if (_rooms isNotEqualTo [] && {!isNull _obj}) then {
        private _strips = [_obj, _rooms] call earthworks_fnc_worldCorridors;
        // (a tunnel with the hubs at both ends)
        (_root getVariable "earthworks_pose") params ["_op", "_od", "_ou"];
        _strips append (([_def get "piece", _op, _od, _ou] call earthworks_fnc_trenchFoot) select { count _x > 7 });
        if (((_root nearEntities ["CAManBase", (_root getVariable "earthworks_radius") + 3]) findIf {
            (getPosASL _x) params ["_mx", "_my", "_mz"];
            alive _x && {_mz < ([_mx, _my] call earthworks_fnc_origHeight) - 1} && {([_mx, _my, _strips] call earthworks_fnc_corridorDist) < 0}
        }) >= 0) then { _sign = 0 };
    };
};
if (_sign == 0) exitWith { ["earthworks_notify", ["Someone is inside", true], _unit] call CBA_fnc_targetEvent };
_p = _p + _sign * _power / ((_def get "work") max 1);
if (_sign < 0 && _p <= 0) exitWith { [_root, side group _unit == (_root getVariable "earthworks_side")] call earthworks_fnc_srvRemove };
[_root, _p] call earthworks_fnc_srvProgress;
