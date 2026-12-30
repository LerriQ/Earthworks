/*
 * earthworks_fnc_soilTexture - colour of the dug earth at a place.
 * The structure of the soil is in its material, the texture is only a colour: the average of the ground within 6 m, so that
 * neighbouring pieces hardly differ. Works on a dedicated server as well. Params: [position]
 */
params ["_pos"];
if (isNil "earthworks_soils") then { earthworks_soils = createHashMap };      // ground texture -> average colour
private _sum = [0, 0, 0];
for "_i" from -6 to 6 step 3 do { for "_j" from -6 to 6 step 3 do {
    private _tex = surfaceTexture [(_pos#0) + _i, (_pos#1) + _j];
    private _col = earthworks_soils get _tex;
    if (isNil "_col") then { _col = ((getTextureInfo _tex) param [2, [0, 0, 0]]) select [0, 3]; earthworks_soils set [_tex, _col] };
    _sum = _sum vectorAdd _col;
} };
(_sum vectorMultiply (1 / 25)) params ["_r", "_g", "_b"];
private _light = (_r + _g + _b) / 3;
if (_light < 0.02) then { _r = 0.30; _g = 0.265; _b = 0.22; _light = 0.262 };      // no such texture
// under grass there is earth: the greener the ground, the more of a brown that is just as bright
private _green = linearConversion [0, 0.15, (_g - _r) / _light, 0, 0.7, true];
// sand may be as bright as it is, but under snow (bright without a colour) there is earth as well
private _snow = linearConversion [0.45, 0.65, _light, 0, 1, true] * linearConversion [0.15, 0.06, (_r - _b) / _light, 0, 1, true];
_green = _green max (0.8 * _snow);
private _want = 0.13 max ((_light min 0.7) * (1 - _snow) + 0.33 * _snow);
private _rgb = [[_r, 1.15], [_g, 1.01], [_b, 0.84]] apply { (((_x#0) / _light) * (1 - _green) + (_x#1) * _green) * _want };
format ["#(argb,8,8,3)color(%1,%2,%3,1.0,CO)", (_rgb#0) toFixed 3, (_rgb#1) toFixed 3, (_rgb#2) toFixed 3]