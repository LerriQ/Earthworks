/*
 * earthworks_fnc_listSend  (server) - tells everybody what is new or gone in earthworks_sites or earthworks_nodes, not the whole list
 * Who joins later asks for all of it once (earthworks_fnc_postInit). Params: ["earthworks_sites" or "earthworks_nodes", [new], [gone]]
 */
params ["_name", ["_new", []], ["_gone", []]];
if (isMultiplayer && {_new isNotEqualTo [] || {_gone isNotEqualTo []}}) then { ["earthworks_list", [_name, _new, _gone]] call CBA_fnc_remoteEvent };
