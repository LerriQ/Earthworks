/*
 * earthworks_fnc_nodeDir
 * Which of the 12 directions of a node is this heading? -1 if it is more than 5 degrees off.
 * Params: [node, heading]
 */
params ["_node", "_h"];
private _k = (_h - ((_node getVariable "earthworks_node")#1)) / 30;
if (abs (_k - round _k) > 5 / 30) exitWith { -1 };
((round _k) + 24) mod 12
