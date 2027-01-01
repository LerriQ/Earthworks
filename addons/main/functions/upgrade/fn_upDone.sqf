/*
 * earthworks_fnc_upDone  (every machine) - sandbags on an edge were finished or taken down: soldiers of the AI go to the slots
 * Behind a bank of earth and below a bridge nobody can shoot: they go to another place of this section
 * Params: [section, name of its variable, value, side, there?]
 */
params ["_host", "_var", "_value", "_side", "_on"];
if (isNull _host) exitWith {};
_host setVariable [_var, _value];      // (the event may be faster than the public variable)
earthworks_aiGraph = []; earthworks_aiSpots = [];
if (!_on) exitWith {};
(_host getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
private _spots = [[_host]] call earthworks_fnc_manSpots;
private _slots = if (_var == "earthworks_par") then { _spots select { (_x#3) && {cos ((_x#1) - _dir - 90) * _side > 0} } } else { _spots };
private _taken = [];
{
    private _u = _x;
    if (!local _u || {isPlayer _u} || {!alive _u} || {!isNull objectParent _u}) then { continue };
    private _post = _u getVariable "earthworks_post"; private _place = _u getVariable ["earthworks_aiPlace", []];
    private _at = if (!isNil "_post") then { _post#0 } else { if (_place isNotEqualTo []) then { _place#0 } else { continue } };
    private _x0 = ((_at#0) - (_pos#0)) * cos _dir - ((_at#1) - (_pos#1)) * sin _dir;
    if ((_side != 2 && {_x0 * _side < 0.4}) || {_at distance2D _pos > 4.5} || {_slots findIf { (_x#0) distance2D _at < 0.25 } >= 0}) then { continue };
    private _free = (_slots select { !(_x in _taken) }) apply { [(_x#0) distance2D _at, _x] };
    _free sort true;
    if (_free isEqualTo []) then { _u setVariable ["earthworks_aiPlace", nil]; continue };
    private _s = _free#0#1; _taken pushBack _s;
    _u setVariable ["earthworks_aiPlace", nil];
    if (!isNil "_post") then { [_u, _s#0, _s#1, false] call earthworks_fnc_manPost };
} forEach ((ASLToAGL _pos) nearEntities ["CAManBase", 6]);
