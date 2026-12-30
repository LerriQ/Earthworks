/* earthworks_fnc_aiRelease  (where the unit is local) - out of the trenches: the engine moves him again. Param: unit */
_this enableAI "PATH";
_this setVariable ["earthworks_aiHold", nil, true];
_this setVariable ["earthworks_aiPlace", nil];
if ((_this getVariable ["earthworks_aiWatch", -1]) >= 0) then { [_this, -1] call earthworks_fnc_aiWatch };
if ((_this getVariable ["earthworks_aiPosture", "AUTO"]) != "AUTO") then {
    _this setUnitPosWeak "AUTO";
    _this setVariable ["earthworks_aiPosture", nil, true];
};
