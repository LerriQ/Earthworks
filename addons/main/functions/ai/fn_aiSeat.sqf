/*
 * earthworks_fnc_aiSeat  (where the unit is local)
 * The weapon or vehicle a soldier was ordered to. The engine drops that order when it finds no way, sometimes
 * within a second, and it never finds one into or out of a trench. The assignment stays: a new one counts as an
 * order for a minute, unless something else is ordered. Also called for men in vehicles, whose seat is no order.
 * Param: unit   Returns: vehicle or objNull
 */
params ["_unit"];
private _veh = assignedVehicle _unit;
private _new = (_unit getVariable ["earthworks_aiSeen", objNull]) isNotEqualTo _veh;
if (_new) then { _unit setVariable ["earthworks_aiSeen", _veh] };
if (!isNull objectParent _unit) exitWith {
    if (!isNil { _unit getVariable "earthworks_aiSeat" }) then { _unit setVariable ["earthworks_aiSeat", nil] };      // done
    objNull
};
if (isNull _veh || {!alive _veh}) exitWith { objNull };
private _order = currentCommand _unit;
if (_order == "GET IN" || {_new && {_order == ""}}) exitWith { _unit setVariable ["earthworks_aiSeat", [_veh, time + 60]]; _veh };
(_unit getVariable ["earthworks_aiSeat", [objNull, 0]]) params ["_was", "_until"];
if (_order == "" && {_was == _veh} && {time < _until}) then { _veh } else { objNull }
