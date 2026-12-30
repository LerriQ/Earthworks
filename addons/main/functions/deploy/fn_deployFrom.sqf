/*
 * earthworks_fnc_deployFrom  (client) - where can the player go from here?
 * Params: [Deployment Point or hideout]   Returns: [the same, places to go to from near to far, text of the action]
 */
params ["_from"];
private _side = side group player;
private _back = !(_from isKindOf "earthworks_deploy_point");
private _list = ([_side] call ([earthworks_fnc_deploySites, earthworks_fnc_deploySigns] select _back)) - [_from];
private _order = _list apply { [_x distance2D _from, _list find _x] };
_order sort true;
_list = _order apply { _list#(_x#1) };
private _text = if (count _list == 1) then {
    private _foes = str _side in (([_list#0, _from] select _back) getVariable ["earthworks_deployFoes", []]);
    format [["Deploy to %1%2", "Go back to %1%2"] select _back, [_list#0] call earthworks_fnc_deployName, ["", " (enemy near by)"] select _foes]
} else { ["Deploy to a hideout...", "Go back to HQ..."] select _back };
[_from, _list, _text]
