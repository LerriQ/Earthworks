/*
 * earthworks_fnc_nodeSet  (server) - changes a public variable of a node
 * For a moment after an object was created a dedicated server can read older values of its public
 * variables again (measured), so it keeps its own copy, which earthworks_fnc_nodeGet prefers.
 * Params: [node, variable, value]
 */
params ["_node", "_name", "_value"];
_node setVariable [_name + "_srv", _value];
_node setVariable [_name, _value, true];
