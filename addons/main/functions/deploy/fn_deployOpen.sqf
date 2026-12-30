/*
 * earthworks_fnc_deployOpen  (client) - the action was chosen: a single place at once, otherwise the list
 * Params: [Deployment Point or hideout the player starts from]
 */
params ["_from"];
if (isNull _from) exitWith {};
private _why = [player] call earthworks_fnc_deployCan;
if (_why != "") exitWith { [_why, true] call earthworks_fnc_notify };
private _list = ([_from] call earthworks_fnc_deployFrom)#1;
if (count _list == 1) exitWith { ["earthworks_srvDeploy", [player, _from, _list#0]] call CBA_fnc_serverEvent };
earthworks_dw = createHashMapFromArray [["from", _from], ["back", !(_from isKindOf "earthworks_deploy_point")], ["rows", []], ["shown", []], ["next", 0]];
createDialog "earthworks_deploy";
