/*
 * earthworks_fnc_checkRules
 * FOB, supply and limit rules. Returns "" or the reason why not.
 * Params: [definition, position, side]
 */
params ["_def", "_pos", "_side"];
if (earthworks_set_simple) exitWith { "" };
if ((_def get "onBuilt") == "earthworks_fnc_fobBuilt") exitWith {
    private _near = earthworks_sites findIf {
        !isNull _x && {(_x getVariable ["earthworks_def", ""]) == (_def get "id")}
        && {_x getVariable ["earthworks_side", sideUnknown] == _side} && {_x distance2D _pos < earthworks_set_fobSpacing}
    };
    ["", format ["Another FOB is closer than %1 m", round earthworks_set_fobSpacing]] select (_near >= 0)
};
if ((_def get "fob") == 0 && {(_def get "cost") == 0}) exitWith { "" };
private _fob = [_pos, _side] call earthworks_fnc_nearFob;
if (isNull _fob) exitWith { format ["Needs a FOB radio within %1 m", round earthworks_set_fobRadius] };
([_def, _fob] call earthworks_fnc_limit) params ["_limit", "_have"];
if (_limit > 0 && {_have >= _limit}) exitWith { format ["Limit reached: %1 %2per FOB", _limit, _def get "kinName"] };
if (earthworks_set_infinite) exitWith { "" };
private _have = _fob getVariable ["earthworks_supply", 0];
if (_have < (_def get "cost")) exitWith { format ["Not enough supplies: %1 of %2", round _have, _def get "cost"] };
""
