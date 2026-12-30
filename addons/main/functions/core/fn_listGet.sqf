/*
 * earthworks_fnc_listGet  (everybody but the server) - see earthworks_fnc_listSend
 * Params: [name, new, gone]   or for somebody who has joined: ["", all nodes, [], all sites]
 */
params ["_name", "_new", "_gone", ["_sites", []]];
if (isServer) exitWith {};
{
    _x params ["_n", "_add"];
    private _list = (missionNamespace getVariable [_n, []]) select { !isNull _x && {!(_x in _gone)} };
    { if (!isNull _x) then { _list pushBackUnique _x } } forEach _add;
    missionNamespace setVariable [_n, _list];
} forEach ([[["earthworks_nodes", _new], ["earthworks_sites", _sites]], [[_name, _new]]] select (_name != ""));
// some of them are not here yet: ask again in a moment
if ((_new + _sites) findIf { isNull _x } >= 0 && {time > (missionNamespace getVariable ["earthworks_asked", -9]) + 2}) then {
    earthworks_asked = time;
    [{ ["earthworks_srvLists", [clientOwner]] call CBA_fnc_serverEvent }, [], 2.5] call CBA_fnc_waitAndExecute;
};
