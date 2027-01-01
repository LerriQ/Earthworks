/* earthworks_fnc_srvRemove  (server) - removes a site completely. Params: [root, refund?] */
params ["_root", ["_refund", false]];
if (isNull _root || {!isNil { _root getVariable "earthworks_gone" }}) exitWith {};
_root setVariable ["earthworks_gone", true];       // see earthworks_fnc_pointGone
private _def = earthworks_defs get (_root getVariable "earthworks_def");
private _was = _root getVariable ["earthworks_built", false];
if ((_def get "type") == "upgrade") then { _root setVariable ["earthworks_built_srv", false] };
if (_was) then {
    private _fn = _def get "onRemoved";
    if (_fn != "") then { [_root] call (missionNamespace getVariable [_fn, {}]) };
};
if ((_def get "type") == "trench") then {
    { [_x, _refund] call earthworks_fnc_srvRemove } forEach ([_root] call earthworks_fnc_upHas);
    [_root, 0] call earthworks_fnc_trenchProgress;
    [_root] call earthworks_fnc_nodeLeave;
};
if (_refund) then {
    private _fob = _root getVariable ["earthworks_fob", objNull];
    if (!isNull _fob && {_fob != _root} && {!isNil { _fob getVariable "earthworks_supply" }}) then {
        _fob setVariable ["earthworks_supply", (_fob getVariable "earthworks_supply") + round ((_root getVariable ["earthworks_paid", 0]) * earthworks_set_refund), true];
    };
};
if (!isNil { _root getVariable "earthworks_supply" }) then {
    earthworks_oldFobs pushBack [getPosASL _root, _root getVariable "earthworks_side", [0, _root getVariable "earthworks_supply"] select _refund];
};
{ deleteVehicle _x } forEach (_root getVariable ["earthworks_parts", []]);
earthworks_sites = earthworks_sites select { !isNull _x && {_x != _root} };
["earthworks_sites", [], [_root]] call earthworks_fnc_listSend;
private _at = getPosASL _root;
deleteVehicle _root;
if ((_def get "type") == "upgrade") exitWith {};
// an open end that had no room for a ramp may have it now
if (!isNil "earthworks_batch") exitWith {};      // (earthworks_fnc_batchEnd looks at them)
[{
    {
        if (!isNull _x && {_x distance2D _this < 14} && {(([_x, "earthworks_cap", ["", []]] call earthworks_fnc_nodeGet)#0) == "end"}) then {
            (_x getVariable "earthworks_capObj") set [1, []];
            [_x] call earthworks_fnc_updateNode;
        };
    } forEach +earthworks_nodes;
    [_this] call earthworks_fnc_rampFit;
}, _at, 0.5] call CBA_fnc_waitAndExecute;
