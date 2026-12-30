/*
 * earthworks_fnc_blastDamage - event handler "HandleDamage" of men near trenches, without ACE medical
 * Returns nothing if the damage is none of our business, so other handlers keep their say.
 */
if (earthworks_blastLog isEqualTo []) exitWith {};
params ["_unit", "", "_damage", "", "_ammo", "_index"];
if (!local _unit) exitWith {};
private _thrown = _ammo == "";        // a covered man is not hurt by the push of the blast either
// (the flag for direct hits is of no use, it is set for every explosion that comes from another machine)
if (!_thrown && {_ammo call earthworks_fnc_blastReach == 0}) exitWith {};
private _part = [_unit, _ammo, _thrown] call earthworks_fnc_blastFactor;
if (_part >= 1) exitWith {};
private _old = if (_index < 0) then { damage _unit } else { _unit getHitIndex _index };
// only his head sticks out: a wound, not certain death
_old + ((_damage - _old) min 1) * _part