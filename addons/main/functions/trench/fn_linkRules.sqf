/*
 * earthworks_fnc_linkRules - FOB and supplies for a connection as a whole. Returns "" or the reason why not
 * Params: [sections, see earthworks_fnc_linkRoute, side]
 */
params ["_list", "_side"];
private _defs = _list apply { earthworks_defs get (_x#4) };
private _cost = 0; { _cost = _cost + (_x get "cost") } forEach _defs;
private _reason = "";
{
    private _def = _defs#_forEachIndex;
    if (_forEachIndex == 0) then { _def = +_def; _def set ["cost", _cost] };
    _reason = [_def, _x#0, _side] call earthworks_fnc_checkRules;
    if (_reason != "") exitWith {};
} forEach _list;
_reason
