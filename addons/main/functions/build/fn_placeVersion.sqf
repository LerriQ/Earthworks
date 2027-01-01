/*
 * earthworks_fnc_placeVersion  (client) - R while placing: the next version of the same thing (class Wheel in buildables.hpp), turned
 * and raised as the one before
 */
if (!earthworks_placing) exitWith {};
private _id = (earthworks_pl get "def") get "id";
private _entry = earthworks_versions getOrDefault [_id, []];
if (_entry isEqualTo []) exitWith {};
private _same = _entry#1;
private _next = ((_same find _id) + 1) mod count _same;
private _keep = ["rot", "lift", "level", "flip", "variant"] apply { [_x, earthworks_pl get _x] };
private _align = (earthworks_pl get "def") get "align";
call earthworks_fnc_placeEnd;
earthworks_wheelVer set [_same#0, _next];
[_same#_next] call earthworks_fnc_startPlacement;
if (!earthworks_placing) exitWith {};
if (((earthworks_pl get "def") get "align") != _align) then { _keep deleteAt 2 };          // (upright walls and others that follow the slope)
{ earthworks_pl set _x } forEach _keep;
playSoundUI ["click", 0.3];
