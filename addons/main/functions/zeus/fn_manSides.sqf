/* earthworks_fnc_manSides - sides of soldiers that count as enemies of the players (all but the players' own if there is no war) */
private _all = [west, east, independent];
private _ours = [];
{ if (!(_x isKindOf "VirtualMan_F")) then { _ours pushBackUnique side group _x } } forEach allPlayers;
private _foes = _all select { private _s = _x; _ours findIf { _x getFriend _s < 0.6 } >= 0 };
if (_foes isEqualTo []) then { _foes = _all - _ours };
if (_foes isEqualTo []) then { _foes = _all };
_foes