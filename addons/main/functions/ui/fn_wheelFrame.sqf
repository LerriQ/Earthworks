/* earthworks_fnc_wheelFrame  (client, every frame while open) - highlights the wedge under the mouse */
params ["_d"];
private _items = _d getVariable ["earthworks_items", []];
if (_items isEqualTo []) exitWith {};
(_d getVariable "earthworks_geom") params ["_cx", "_cy", "_size"];
getMousePosition params ["_mx", "_my"];
private _dx = (_mx - _cx) / pixelW; private _dy = (_my - _cy) / pixelH;
private _r = sqrt (_dx * _dx + _dy * _dy) / _size;
private _wn = 2 max (12 min count _items);
private _hover = -1;
if (_r > 0.215 && _r < 0.60) then {
    private _a = ((_dx atan2 -_dy) + 360 + 180 / _wn) mod 360;
    _hover = floor (_a / (360 / _wn));
    if (_hover >= count _items) then { _hover = -1 };
};
if (_hover == (_d getVariable "earthworks_hover")) exitWith {};
_d setVariable ["earthworks_hover", _hover];
{
    private _bad = ((_items select _forEachIndex)#4) != "";
    _x ctrlSetTextColor (if (_forEachIndex == _hover) then { [[0.62, 0.34, 0.05, 1], [0.42, 0.12, 0.08, 1]] select _bad } else { [[0.07, 0.08, 0.07, 0.98], [0.07, 0.06, 0.06, 0.85]] select _bad });
} forEach (_d getVariable "earthworks_wedges");
(_d getVariable "earthworks_center") params ["_pre", "_info"];
if (_hover < 0) exitWith {
    _pre ctrlSetText "";
    private _name = if (earthworks_wheelCat == "") then { "Build" } else { (earthworks_cats select (earthworks_cats findIf { (_x#0) == earthworks_wheelCat }))#1 };
    _info ctrlSetStructuredText parseText format ["<t align='center' size='1.3' font='RobotoCondensedBold'>%1</t><br/><t align='center' size='0.85' color='#c0c0c0'>Point at a segment</t>", _name];
};
(_items select _hover) params ["", "", "_title", "_text", "_problem", "", "_preview"];
_pre ctrlSetText _preview;
private _warn = if (_problem == "") then { "" } else { format ["<br/><t align='center' size='0.85' color='#ff8060'>%1</t>", _problem] };
_info ctrlSetStructuredText parseText format ["<t align='center' size='1.15' font='RobotoCondensedBold'>%1</t><br/><t align='center' size='0.82' color='#e0e0e0'>%2</t>%3", _title, _text, _warn];
playSoundUI ["click", 0.15];
