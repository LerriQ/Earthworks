/* earthworks_fnc_deployLoad  (window opened) - Params: [display] */
params ["_disp"];
if (isNil "earthworks_dw") exitWith { _disp closeDisplay 2 };
uiNamespace setVariable ["earthworks_deployDisplay", _disp];
if (earthworks_dw get "back") then {
    (_disp displayCtrl 1) ctrlSetText "  EARTHWORKS: GO BACK TO HQ";
    (_disp displayCtrl 2) ctrlSetText "Deployment Point";
    (_disp displayCtrl 60) ctrlSetText "GO BACK";
};
(_disp displayCtrl 10) ctrlAddEventHandler ["LBSelChanged", { [true] call earthworks_fnc_deployUpdate }];
(_disp displayCtrl 10) ctrlAddEventHandler ["LBDblClick", { call earthworks_fnc_deployPress }];
(_disp displayCtrl 60) ctrlAddEventHandler ["ButtonClick", { call earthworks_fnc_deployPress }];
(_disp displayCtrl 61) ctrlAddEventHandler ["ButtonClick", { (ctrlParent (_this#0)) closeDisplay 2 }];
[] call earthworks_fnc_deployUpdate;
ctrlSetFocus (_disp displayCtrl 10);
[{
    params ["_disp", "_h"];
    if (isNull _disp) exitWith { [_h] call CBA_fnc_removePerFrameHandler };
    [] call earthworks_fnc_deployUpdate;
}, 0.5, _disp] call CBA_fnc_addPerFrameHandler;
