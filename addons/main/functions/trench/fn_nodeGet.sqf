/* earthworks_fnc_nodeGet - public variable of a node, see earthworks_fnc_nodeSet. Params: [node, variable, default] */
params ["_node", "_name", "_default"];
_node getVariable [_name + "_srv", _node getVariable [_name, _default]]
