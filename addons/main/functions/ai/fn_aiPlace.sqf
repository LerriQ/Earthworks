/*
 * earthworks_fnc_aiPlace  (where the unit is local) - a place of his own on a firing step, like the positions in a house
 * Nobody else gets it as long as he keeps it (variable earthworks_aiPlace of the unit). The lane and the crossings
 * stay free. If possible 2.4 m from the next man, 1.3 m where it is crowded.
 * Params: [unit, around this place ASL, not closer to it than, not further along the trench than, how much his own
 *         way there counts]
 * Returns: [place ASL, heading over the edge, the place it was looked for], [] = nothing free. earthworks_fnc_aiLead adds
 *          true when he has arrived there
 */
params ["_unit", "_at", ["_min", 0], ["_max", 25], ["_own", 0.7]];
(call earthworks_fnc_aiGraph) params ["_pos", "", "", "_roofed"];
if (_pos isEqualTo []) exitWith { [] };
private _ds = _pos apply { _x distance2D _at }; private _m = selectMin _ds;
if (_m > 3) exitWith { [] };
private _dist = ((_ds find _m) call earthworks_fnc_aiDist)#0;
private _list = [];
{
    _x params ["_p", "_h", "_i"];
    private _d = (_dist#_i) max (_p distance2D _at);
    if (_d <= _max && {_p distance2D _at >= _min}) then { _list pushBack [_d + _own * (_unit distance2D _p) + ([0, 5] select (_i in _roofed)), _forEachIndex] };
} forEach (call earthworks_fnc_aiPlaces);
if (_list isEqualTo []) exitWith { [] };
_list sort true;
// taken: what others have reserved, also when they are still far away on their way there, and where somebody stands
private _taken = [];
{
    if (_x != _unit) then {
        private _his = _x getVariable ["earthworks_aiPlace", []];
        private _p = if (_his isNotEqualTo []) then { _his#0 } else {
            private _other = _x; private _k = earthworks_aiLed findIf { (_x#0) == _other };
            if (_k < 0) then { getPosASL _x } else { ((earthworks_aiLed#_k)#1) select -1 }
        };
        if (_p distance2D _at < _max + 5) then { _taken pushBack _p };
        if (!isNil { _x getVariable "earthworks_post" }) then { _taken pushBack ((_x getVariable "earthworks_post")#0) };
    };
} forEach (allUnits select { isNull objectParent _x });
private _best = []; private _second = [];
private _spots = call earthworks_fnc_aiPlaces;
{
    _x params ["_cost", "_i"];
    if (_best isNotEqualTo [] || {_second isNotEqualTo [] && {_cost > (_second#0) + 8}}) exitWith {};
    private _p = (_spots#_i)#0;
    private _room = 99;
    { _room = _room min (_x distance2D _p) } forEach _taken;
    if (_room > 2.4) then { _best = [_cost, _i] } else { if (_room > 1.3 && {_second isEqualTo []}) then { _second = [_cost, _i] } };
} forEach _list;
if (_best isEqualTo []) then { _best = _second };
if (_best isEqualTo []) exitWith { [] };
(_spots#(_best#1)) params ["_p", "_h"];
private _mine = [_p, _h, +_at];
_unit setVariable ["earthworks_aiPlace", _mine];
_mine
