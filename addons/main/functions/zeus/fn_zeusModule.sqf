/*
 * earthworks_fnc_zeusModule - the module "Man the Trenches" was placed (event of its class, on every machine)
 * On a soldier: his group. On the ground: the enemy infantry around it. The window opens where the Zeus is.
 */
params ["_logic"];
_logic hideObject true;
if (!local _logic) exitWith {};
[{      // a moment later the module knows what it was placed on
    params ["_logic"];
    if (isNull _logic) exitWith {};
    private _on = attachedTo _logic;
    private _at = getPosASL _logic;
    deleteVehicle _logic;
    if (!isNull _on) then { _at = getPosASL _on };
    [_at, if (isNull _on) then { [] } else { [group effectiveCommander _on] }] call earthworks_fnc_zeusOpen;
}, [_logic]] call CBA_fnc_execNextFrame;