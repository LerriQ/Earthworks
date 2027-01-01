/*
 * earthworks_fnc_pointGone  (server, event "Deleted" of earthworks_point) - the centre of a site or a node was deleted by somebody else
 * Both are invisible, but Zeus can get hold of them when a script makes all objects editable for him. Without them the hole would
 * stay for good. The object and its variables are still there while this runs.
 * What the mod takes away itself has the variable earthworks_gone. Params: [object]
 */
params ["_old"];
if (!isServer || {!isNil { _old getVariable "earthworks_gone" }}) exitWith {};
if (isNil { _old getVariable "earthworks_node" }) exitWith { [_old] call earthworks_fnc_srvRemove };
// a node: its sections are still there, so it gets a successor that knows the same
private _pos = (_old getVariable "earthworks_node")#0;
private _new = createVehicle ["earthworks_point", ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
_new setPosASL _pos;
{ _new setVariable [_x, _old getVariable _x, _x in ["earthworks_node", "earthworks_arms", "earthworks_cap"]] } forEach (allVariables _old);
_new addEventHandler ["Deleted", { _this call earthworks_fnc_pointGone }];
{
    if (!isNull _x) then { _x setVariable ["earthworks_links", (_x getVariable ["earthworks_links", []]) apply { if (_x isEqualTo _old) then { _new } else { _x } }, true] };
} forEach ([_new, "earthworks_arms", []] call earthworks_fnc_nodeGet);
earthworks_nodes = (earthworks_nodes select { !isNull _x && {!(_x isEqualTo _old)} }) + [_new];
["earthworks_nodes", [_new], [_old]] call earthworks_fnc_listSend;
