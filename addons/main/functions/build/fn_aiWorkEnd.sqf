/* earthworks_fnc_aiWorkEnd  (where the unit is local) - undoes what earthworks_fnc_aiWork switched off. Param: unit */
{ _this enableAI _x } forEach ["ANIM", "AUTOCOMBAT", "SUPPRESSION"];
_this setUnitPos "AUTO";
_this doWatch objNull;
if (!isPlayer _this) then { _this doFollow leader _this };
_this setVariable ["earthworks_workSpot", nil];
_this setVariable ["earthworks_aiWorker", nil, true];
_this setVariable ["earthworks_aiWorkRun", nil];
