/*
 * earthworks_fnc_nodeLeave  (server) - a section is gone: free its direction, remove nodes nobody uses
 * Params: [root of the section]
 */
params ["_root"];
private _gone = [];
{
    private _node = _x;
    if (!isNull _node) then {
        private _arms = ([_node, "earthworks_arms", []] call earthworks_fnc_nodeGet) apply { if (_x isEqualTo _root) then { objNull } else { _x } };
        [_node, "earthworks_arms", _arms] call earthworks_fnc_nodeSet;
        if (_arms findIf { !isNull _x } < 0) then { _gone pushBack _node };
    };
} forEach (_root getVariable ["earthworks_links", []]);
if (_gone isNotEqualTo []) then {
    ["earthworks_nodes", [], _gone] call earthworks_fnc_listSend;       // (before they are deleted: afterwards nobody knows which ones)
    { _x setVariable ["earthworks_gone", true]; { deleteVehicle _x } forEach ((_x getVariable ["earthworks_upCaps", [[], []]])#1); deleteVehicle _x } forEach _gone;
    earthworks_nodes = earthworks_nodes select { !isNull _x && {!(_x in _gone)} };
};
