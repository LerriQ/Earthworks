/* earthworks_fnc_fobBuilt  (server) - a finished radio becomes a FOB */
params ["_root"];
private _side = _root getVariable "earthworks_side";
if (isNil { _root getVariable "earthworks_supply" }) then {
    // replacing a radio must not print new supplies: carry on with what the old one had
    private _i = earthworks_oldFobs findIf { (_x#1) == _side && {(_x#0) distance2D _root < earthworks_set_fobSpacing} };
    _root setVariable ["earthworks_supply", if (_i < 0) then { earthworks_set_startSupply } else { (earthworks_oldFobs deleteAt _i)#2 }, true];
};
{
    if (!isNull _x && {_x != _root} && {isNull (_x getVariable ["earthworks_fob", objNull])}
        && {(_x getVariable ["earthworks_side", sideUnknown]) == _side} && {_x distance2D _root <= earthworks_set_fobRadius}) then {
        _x setVariable ["earthworks_fob", _root, true];
    };
} forEach earthworks_sites;
earthworks_fobs = (missionNamespace getVariable ["earthworks_fobs", []]) select { !isNull _x };
earthworks_fobs pushBackUnique _root;
publicVariable "earthworks_fobs";
["earthworks_notify", [["FOB established. Bring supply trucks to keep building.", "FOB established."] select (earthworks_set_infinite || earthworks_set_simple)], units (_root getVariable ["earthworks_builderGroup", grpNull])] call CBA_fnc_targetEvent;
