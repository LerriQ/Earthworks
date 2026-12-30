/*
 * earthworks_fnc_isEngineer - unit trait, ACE engineer or config engineer
 */
params ["_unit"];
_unit getUnitTrait "engineer"
    || { (_unit getVariable ["ACE_IsEngineer", 0]) in [1, 2, true] }
    || { getNumber (configOf _unit >> "engineer") > 0 }
