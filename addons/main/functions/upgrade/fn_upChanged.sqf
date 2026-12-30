/*
 * earthworks_fnc_upChanged  (server, or the editor) - a net or parapet was finished or taken down
 * Tells the soldiers of the AI where the slots are and fills the corners between two sections that have the same.
 * Params: [root of the upgrade]
 */
params ["_root"];
(_root getVariable ["earthworks_on", [objNull, 0]]) params ["_host", "_side"];
private _on = _root getVariable ["earthworks_built_srv", false];
if (_on && {_side == 0}) then {
    private _o = (_root getVariable ["earthworks_parts", []]) param [0, objNull];
    if (!isNull _o) then { _o setObjectTextureGlobal [0, [(_root getVariable "earthworks_pose")#0] call earthworks_fnc_upColour] };
};
if (isNull _host) exitWith {};
if (_side == 0) then { _host setVariable ["earthworks_net", _on, true] } else {
    private _par = +(_host getVariable ["earthworks_par", [false, false]]);
    _par set [[1, 0] select (_side > 0), _on];
    _host setVariable ["earthworks_par", _par, true];
    if (!is3DEN) then { ["earthworks_upDone", [_host, _par, _side, _on]] call CBA_fnc_globalEvent };
};
{ if (!isNull _x) then { [_x] call earthworks_fnc_upCap } } forEach (_host getVariable ["earthworks_links", []]);
