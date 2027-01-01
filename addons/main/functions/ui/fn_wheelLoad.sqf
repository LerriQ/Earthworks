/* earthworks_fnc_wheelLoad  (client) - onLoad of the wheel dialog. Params: [display] */
params ["_d"];
uiNamespace setVariable ["earthworks_wheelDisplay", _d];
_d setVariable ["earthworks_ctrls", []];
_d setVariable ["earthworks_hover", -2];
_d setVariable ["earthworks_page", 0];
_d displayAddEventHandler ["MouseButtonDown", {
    params ["_d", "_button"];
    [_d, _button] call earthworks_fnc_wheelClick;
    true
}];
// what has several versions: the mouse wheel changes them
_d displayAddEventHandler ["MouseZChanged", {
    _this call earthworks_fnc_wheelScroll;
    true
}];
_d displayAddEventHandler ["KeyDown", {
    params ["_d", "_key"];
    if (_key == 0x01 || {_key == 0x0E}) exitWith { [_d, 1] call earthworks_fnc_wheelClick; true };       // Esc, Backspace
    if (_key >= 0x02 && _key <= 0x0B) exitWith {                                                     // 1 .. 0
        private _i = _key - 2;
        if (_i < count (_d getVariable ["earthworks_items", []])) then {
            _d setVariable ["earthworks_hover", _i];
            [_d, 0] call earthworks_fnc_wheelClick;
        };
        true
    };
    false
}];
[_d, earthworks_wheelCat] call earthworks_fnc_wheelFill;
_d setVariable ["earthworks_pfh", [{
    params ["_args", "_h"];
    _args params ["_d"];
    if (isNull _d) exitWith { [_h] call CBA_fnc_removePerFrameHandler };
    [_d] call earthworks_fnc_wheelFrame;
}, 0, [_d]] call CBA_fnc_addPerFrameHandler];
