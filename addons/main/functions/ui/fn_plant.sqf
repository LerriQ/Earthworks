/*
 * earthworks_fnc_plant  (client) - a bush of the kind that suits the place, as a local simple object
 * Params: [position ASL, height in metres, up, heading added to the chance of the place]   Returns: [object, size, height of its middle]
 * Dry Mediterranean bushes, those of Livonia, those of Tanoa, or bare ones in the snow: what grows around decides. The same place always gets the same bush.
 */
params ["_pos", "_high", ["_up", [0, 0, 1]], ["_turn", 0]];
if (isNil "earthworks_bushKind") then {
    private _votes = [0, 0, 0];
    {
        private _m = toLowerANSI ((getModelInfo _x)#1);
        private _i = switch (true) do { case ("vegetation_f_exp" in _m): { 2 }; case ("plants_f\" in _m && {"a3\" in _m}): { 0 }; case ("enoch" in _m): { 1 }; default { -1 } };
        if (_i >= 0) then { _votes set [_i, (_votes#_i) + 1] };
    } forEach ((nearestTerrainObjects [[_pos#0, _pos#1], ["BUSH", "TREE", "SMALL TREE"], 400, false, true]) select [0, 120]);
    (((getTextureInfo (surfaceTexture [_pos#0, _pos#1])) param [2, [0.3, 0.3, 0.2]]) select [0, 3]) params ["_r", "_g", "_b"];
    private _light = (_r + _g + _b) / 3;
    earthworks_bushKind = if (_light > 0.55 && {(_r - _b) < 0.1 * _light}) then { 3 } else {
        if (selectMax _votes > 3) then { _votes find selectMax _votes } else { [0, 1] select (_g > 1.0 * _r || {_light < 0.2}) }
    };
};
private _list = ([
    ["a3\plants_f\bush\b_ficusc1s_f.p3d", "a3\plants_f\bush\b_ficusc2s_f.p3d", "a3\plants_f\bush\b_neriumo2d_f.p3d"],
    ["a3\vegetation_f_enoch\bush\b_sambucusnigra_1s.p3d", "a3\vegetation_f_enoch\bush\b_prunusspinosa_1s.p3d", "a3\vegetation_f_enoch\bush\b_corylus_heterophylla_1.p3d"],
    ["a3\vegetation_f_exp\shrub\b_cestrum_f.p3d", "a3\vegetation_f_exp\shrub\b_calochlaena_f.p3d"],
    ["a3\plants_f\bush\b_ficusc2d_f.p3d"]
]) select earthworks_bushKind;
private _seed = abs (sin ((_pos#0) * 12.9898 * 57.29 + (_pos#1) * 78.233 * 57.29)) * 43758.5453;
private _o = createSimpleObject [_list select floor ((_seed mod 1) * count _list), _pos, true];
(0 boundingBoxReal _o) params ["_lo", "_hi"];
private _size = 1.35 * _high / (((_hi#2) - (_lo#2)) max 0.5);           // (the box around a bush is larger than what one sees)
private _h = 360 * ((_seed * 7.3) mod 1) + _turn;
_o setVectorDirAndUp [vectorNormalized [sin _h, cos _h, -((sin _h) * (_up#0) + (cos _h) * (_up#1)) / ((_up#2) max 0.3)], _up];
private _mid = _size * ((boundingCenter _o)#2);
_o setPosWorld (_pos vectorAdd (_up vectorMultiply _mid));
_o setObjectScale _size;
[_o, _size, _mid]
