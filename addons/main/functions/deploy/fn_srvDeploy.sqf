/*
 * earthworks_fnc_srvDeploy  (server) - somebody wants to travel between a Deployment Point and a hideout
 * Everything is checked twice: when he asks and again after the delay. Params: [unit, from, to, after the delay?]
 */
params ["_unit", "_from", "_to", ["_go", false]];
if (isNull _unit) exitWith {};
if (_go) then { _unit setVariable ["earthworks_deploying", nil] };
private _say = { params ["_text", ["_bad", true]]; if (isPlayer _unit) then { ["earthworks_notify", [_text, _bad], _unit] call CBA_fnc_targetEvent } };
private _side = side group _unit;
private _back = !(_from in earthworks_signs);
private _sign = [_from, _to] select _back; private _home = [_to, _from] select _back;
private _why = switch (true) do {
    case (!earthworks_set_deploy): { "Travelling is switched off" };
    case (!(_sign in ([_side] call earthworks_fnc_deploySigns))): { "The Deployment Point is gone" };
    case (!(_home in ([_side] call earthworks_fnc_deploySites))): { "This hideout does not exist any more" };
    case (_back && {!([_unit, _home] call earthworks_fnc_deployIn)}): { "You have left the hideout" };
    case (!_back && {_unit distance _sign > 8}): { "You have left the Deployment Point" };
    case ([_home, _side] call earthworks_fnc_deployFoes): { "Enemy near by" };
    default { [_unit] call earthworks_fnc_deployCan };
};
if (_why != "") exitWith { [_why] call _say };
private _name = [_to] call earthworks_fnc_deployName;
if (!_go && {earthworks_set_deployDelay >= 0.5}) exitWith {
    if (time < (_unit getVariable ["earthworks_deploying", -1])) exitWith {};        // he has asked already
    _unit setVariable ["earthworks_deploying", time + earthworks_set_deployDelay + 1];
    [format [["Deploying to %1 in %2 s. Stay here", "Going back to %1 in %2 s. Stay here"] select _back, _name, round earthworks_set_deployDelay], false] call _say;
    [{ _this call earthworks_fnc_srvDeploy }, [_unit, _from, _to, true], earthworks_set_deployDelay] call CBA_fnc_waitAndExecute;
};
private _party = [_unit] call earthworks_fnc_deployParty;
private _places = [_to, 1] call earthworks_fnc_deployPlaces;
if (count _party > 1 && {_places isNotEqualTo []}) then {
    private _wish = [];
    if (!_back) then {
        // the places where earthworks_fnc_aiTrench would send his men in a room: they arrive there and need not change about
        private _spots = [_places#0#0] call earthworks_fnc_roomPlaces;
        private _others = units _unit - [leader _unit];
        _wish = (_party select [1]) apply { private _n = _others find _x; if (_n < 0) then { [] } else { _spots param [_n, []] } };
    };
    _places append ([_to, count _party - 1, _wish] call earthworks_fnc_deployPlaces);
};
if (_places isEqualTo []) exitWith { [format ["No free place in %1, try again in a moment", _name]] call _say };
{
    (_places#_forEachIndex) params ["_pos", "_dir"];
    ["earthworks_deployMove", [_x, _pos, _dir, !_back, _name], _x] call CBA_fnc_targetEvent;
} forEach (_party select [0, count _places]);
private _left = count _party - count _places;
if (_left > 0) then { [{ _this call CBA_fnc_targetEvent }, ["earthworks_notify", [format ["No free place for %1 of your soldiers", _left], true], _unit], 2] call CBA_fnc_waitAndExecute };
