/* earthworks_fnc_zeusLoad  (window opened) - sets the controls to the choices of earthworks_zm and shows the places live */
params ["_disp"];
uiNamespace setVariable ["earthworks_zeusDisplay", _disp];
if (isNil "earthworks_zm") exitWith { _disp closeDisplay 2 };
private _s = _disp displayCtrl 20; _s sliderSetRange [1.5, 15]; _s sliderSetSpeed [0.5, 2]; _s sliderSetPosition (earthworks_zm get "space");
_s ctrlAddEventHandler ["SliderPosChanged", { earthworks_zm set ["space", 0.5 * round (2 * (_this#1))]; earthworks_zm set ["dirty", true] }];
_s = _disp displayCtrl 22; _s sliderSetRange [10, 300]; _s sliderSetSpeed [10, 50]; _s sliderSetPosition (earthworks_zm get "radius");
_s ctrlAddEventHandler ["SliderPosChanged", { earthworks_zm set ["radius", 10 * round ((_this#1) / 10)]; earthworks_zm set ["dirty", true] }];
// compass: north at the top, the middle means all round
{ (_disp displayCtrl (10 + _forEachIndex)) setVariable ["earthworks_dir", _x] } forEach [315, 0, 45, 270, -1, 90, 225, 180, 135];
{ (_disp displayCtrl (30 + _forEachIndex)) setVariable ["earthworks_side", _x] } forEach [west, east, independent];
{ (_disp displayCtrl _x) ctrlAddEventHandler ["ButtonClick", { _this call earthworks_fnc_zeusPress }] } forEach [10, 11, 12, 13, 14, 15, 16, 17, 18, 30, 31, 32, 35, 36, 41, 42, 43, 44, 60, 61];
(_disp displayCtrl 40) ctrlAddEventHandler ["CheckedChanged", { earthworks_zm set ["quick", (_this#1) == 1]; earthworks_zm set ["dirty", true] }];
if ((earthworks_zm get "groups") isEqualTo []) then { (_disp displayCtrl 35) ctrlEnable false };
_disp displayAddEventHandler ["Unload", {
    removeMissionEventHandler ["Draw3D", missionNamespace getVariable ["earthworks_zeusDrawEH", -1]];
    earthworks_zeusDrawEH = -1;
}];
earthworks_zeusDrawEH = addMissionEventHandler ["Draw3D", { call earthworks_fnc_zeusDraw }];
call earthworks_fnc_zeusUpdate;