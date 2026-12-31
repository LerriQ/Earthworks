/*
 * earthworks_fnc_canBuild - does the role of this unit allow it to place structures? (settings "Who can build")
 * Unit traits are only certain where the unit is local
 */
params ["_unit"];
private _own = _unit getVariable "earthworks_canBuild";
if (!isNil "_own") exitWith { _own };
if (earthworks_set_role == 3) exitWith { false };
if (earthworks_set_role == 2 || {earthworks_set_role == 1 && {leader _unit == _unit}} || {[_unit] call earthworks_fnc_isEngineer}) exitWith { true };
if (earthworks_set_roleMedic && {_unit getUnitTrait "medic" || {(_unit getVariable ["ace_medical_medicClass", 0]) in [1, 2]}}) exitWith { true };
if (earthworks_set_roleExplosive && {_unit getUnitTrait "explosiveSpecialist" || {_unit getVariable ["ACE_isEOD", false]}}) exitWith { true };
if (earthworks_roleWords isEqualTo []) exitWith { false };
// "Autorifleman@Alpha 1-1": only the part before the @ is the role
private _names = [toLower ((roleDescription _unit splitString "@") param [0, ""]), toLower getText (configOf _unit >> "displayName"), toLower typeOf _unit];
(earthworks_roleWords findIf { private _word = _x; (_names findIf { _word in _x }) >= 0 }) >= 0