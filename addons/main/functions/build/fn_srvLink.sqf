/*
 * earthworks_fnc_srvLink  (server) - joins two trenches: all sections or none
 * Params: [sections, see earthworks_fnc_linkRoute, unit]
 */
params ["_list", "_unit"];
if (!alive _unit || {_list isEqualTo []} || {count _list > 24}) exitWith {};
private _reason = "";
if (_list findIf { isNil { earthworks_defs get (_x#4) } || {((earthworks_defs get (_x#4)) get "fits") < 1 && {(_x#4) != "TunnelEntrance"}} } >= 0) exitWith {};
if (_list findIf { _unit distance2D (_x#0) <= earthworks_set_reach + 15 } < 0) then { _reason = "Too far away" };
if (_reason == "") then { _reason = [_list, side group _unit] call earthworks_fnc_linkRules };
if (_reason == "") then { _reason = [_list] call earthworks_fnc_linkCheck };
if (_reason != "") exitWith { ["earthworks_notify", [_reason, true], _unit] call CBA_fnc_targetEvent };
private _joins = [];
{ { if (!isNull (_x#2)) then { _joins pushBackUnique (_x#2) } } forEach (_x#3) } forEach _list;
private _made = []; private _hadNodes = +earthworks_nodes;
{
    _x params ["_pos", "_dir", "_up", "_ends", "_id"];
    private _root = [_id, _pos, _dir, _up, _unit, _ends, false, false, objNull, _joins] call earthworks_fnc_srvPlace;
    if (isNull _root) exitWith {
        {   // (nothing was dug: all supplies come back)
            private _fob = _x getVariable ["earthworks_fob", objNull];
            if (!isNull _fob) then { _fob setVariable ["earthworks_supply", (_fob getVariable ["earthworks_supply", 0]) + (_x getVariable ["earthworks_paid", 0]), true] };
            [_x] call earthworks_fnc_srvRemove;
        } forEach _made;
        _made = [];
    };
    _made pushBack _root;
} forEach _list;
["earthworks_nodes", earthworks_nodes - _hadNodes] call earthworks_fnc_listSend;
["earthworks_sites", _made] call earthworks_fnc_listSend;
_made
