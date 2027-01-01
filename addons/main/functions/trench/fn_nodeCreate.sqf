/*
 * earthworks_fnc_nodeCreate  (server) - a new node on the original ground
 * Its directions are the given heading and every 30 degrees from there. Public, also for late joiners:
 * earthworks_node [position ASL, base heading, side, level: 0 = trench, 1 = tunnel], earthworks_arms [12 sections or objNull], earthworks_cap [model, pose]
 * Params: [position ASL, heading, side, tell everybody the new list of nodes?, level]
 */
params ["_pos", "_h", "_side", ["_publish", true], ["_level", 0]];
private _node = createVehicle ["earthworks_point", ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
_node setPosASL _pos;
_node addEventHandler ["Deleted", { _this call earthworks_fnc_pointGone }];
_node setVariable ["earthworks_node", [_pos, _h - 30 * floor (_h / 30), _side, _level], true];
[_node, "earthworks_arms", [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11] apply { objNull }] call earthworks_fnc_nodeSet;
[_node, "earthworks_cap", ["", []]] call earthworks_fnc_nodeSet;
earthworks_nodes = earthworks_nodes select { !isNull _x };
earthworks_nodes pushBack _node;
if (_publish) then { ["earthworks_nodes", [_node]] call earthworks_fnc_listSend };
_node
