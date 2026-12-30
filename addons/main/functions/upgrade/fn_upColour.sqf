/* earthworks_fnc_upColour - the net for this place: green where things grow, sand where they do not. Params: [position]   Returns: texture */
params ["_pos"];
private _sum = [0, 0, 0];
{ _sum = _sum vectorAdd (((getTextureInfo (surfaceTexture [(_pos#0) + (_x#0), (_pos#1) + (_x#1)])) param [2, [0, 0, 0]]) select [0, 3]) } forEach [[0, 0], [8, 0], [-8, 0], [0, 8], [0, -8]];
_sum params ["_r", "_g", "_b"];
// (dry grass is yellow: green against red tells it from sand. Dark ground without a colour of its own is earth: green)
private _light = (_r + _g + _b) / 15;
format ["z\earthworks\addons\trenches\data\earthworks_net%1_ca.paa", ["", "_arid"] select (_light > 0.27 && {_g < 0.985 * _r})]
