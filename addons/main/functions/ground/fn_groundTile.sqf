/*
 * earthworks_fnc_groundTile - a new ground tile gets its share of a painted picture. Params: [tile, size, model no., x, y, turned]
 */
params ["_o", "_s", "_idx", "_mx", "_my", "_turn"];
if (!earthworks_set_ground) exitWith {};
private _i = floor (_mx / _s); private _j = floor (_my / _s);
private _gi = floor (_i / 4); private _gj = floor (_j / 4);
private _mat = format ["z\earthworks\addons\trenches\data\ground\t%1%2_%3%4_%5.rvmat", _idx, ["a", "b"] select _turn, _i - 4 * _gi, 3 - (_j - 4 * _gj), earthworks_groundLight];
private _key = [round (_s * 1000), _gi, _gj];
private _have = earthworks_groundAll get _key;
if (isNil "_have") then {
    earthworks_groundAll set [_key, ["", [[_o, _mat]], false, (_gi + 0.5) * 4 * _s, (_gj + 0.5) * 4 * _s, 4 * _s * 1.03125, 0, [256, 512] select (_s > 1.6)]];
    earthworks_groundTodo pushBack [0, _key]; earthworks_groundSort = true;
} else {
    (_have#1) pushBack [_o, _mat];
    if (_have#2) then { _o setObjectMaterial [0, _mat]; _o setObjectTexture [0, [_have] call earthworks_fnc_groundName] };
};
if (earthworks_heatOn) then { earthworks_heatTodo pushBack _o };
