/*
 * earthworks_fnc_upChanged  (server, or the editor) - an upgrade was finished or taken down
 * Tells the soldiers of the AI where the slots are and fills the corners between two sections that have the same.
 * Params: [root of the upgrade]
 */
params ["_root"];
(_root getVariable ["earthworks_on", [objNull, 0]]) params ["_host", "_side"];
private _on = _root getVariable ["earthworks_built_srv", false];
private _kind = (earthworks_defs getOrDefault [_root getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["up", ""];
if (_on) then {
    private _o = (_root getVariable ["earthworks_parts", []]) param [0, objNull];
    if (!isNull _o) then { [_o, typeOf _o, (_root getVariable "earthworks_pose")#0, true] call earthworks_fnc_upPaint };
};
if (isNull _host) exitWith {};
// what the section knows: earthworks_net, earthworks_bridge, and for its edges [right?, left?] earthworks_par (sandbags) and earthworks_bank (earth)
switch (_kind) do {
    case "net": { _host setVariable ["earthworks_net", _on, true] };
    case "bridge": {
        _host setVariable ["earthworks_bridge", _on, true];
        if (!is3DEN) then { ["earthworks_upDone", [_host, "earthworks_bridge", _on, _side, _on]] call CBA_fnc_globalEvent };
    };
    default {
        private _var = ["earthworks_par", "earthworks_bank"] select (_kind == "bank");
        private _edges = +(_host getVariable [_var, [false, false]]);
        _edges set [[1, 0] select (_side > 0), _on];
        _host setVariable [_var, _edges, true];
        if (!is3DEN) then { ["earthworks_upDone", [_host, _var, _edges, _side, _on]] call CBA_fnc_globalEvent };
    };
};
{ if (!isNull _x) then { [_x] call earthworks_fnc_upCap } } forEach (_host getVariable ["earthworks_links", []]);
