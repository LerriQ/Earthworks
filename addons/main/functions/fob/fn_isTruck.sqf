/* earthworks_fnc_isTruck - can this vehicle haul supplies? */
params ["_veh"];
!isNull _veh && {alive _veh} && {_veh isKindOf "Truck_F" || {_veh getVariable ["earthworks_isTruck", false]}}
