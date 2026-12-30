/*
 * earthworks_fnc_aiBoard  (where the unit is local) - he stands beside the weapon or vehicle he was ordered to: get in
 * Params: [unit, vehicle]
 */
params ["_unit", "_veh"];
if (!alive _veh) exitWith {};
(assignedVehicleRole _unit) params [["_role", "gunner"], ["_turret", [0]]];
switch (toLowerANSI _role) do {
    case "driver": { if (isNull driver _veh) then { _unit moveInDriver _veh } };
    case "cargo": { _unit moveInCargo _veh };
    default { if (isNull (_veh turretUnit _turret)) then { _unit moveInTurret [_veh, _turret] } };
};
