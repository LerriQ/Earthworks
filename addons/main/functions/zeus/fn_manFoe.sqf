/*
 * earthworks_fnc_manFoe - the way to the enemy, seen from a place. Players come first, then everybody else
 * Params: [position, soldiers]   Returns: heading, -1 = there is no enemy
 */
params ["_at", "_men"];
if (_men isEqualTo []) exitWith { -1 };
private _side = side group (_men#0);
private _foes = allUnits select { alive _x && {!(_x isKindOf "VirtualMan_F")} && {(side group _x) getFriend _side < 0.6} && {side group _x != civilian} && {_x distance2D _at < 5000} };
private _players = _foes select { isPlayer _x && {_x != player || {isNull curatorCamera}} };
if (_players isNotEqualTo []) then { _foes = _players };
if (_foes isEqualTo []) exitWith { -1 };
private _d = _foes apply { _x distance2D _at };
_at getDir (_foes select (_d find selectMin _d))