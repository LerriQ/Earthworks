/* earthworks_fnc_zeusDraw  (window open, every frame) - who will stand where, and where he looks */
if (isNil "earthworks_zm") exitWith {};
if (diag_tickTime > (earthworks_zm get "next") || {earthworks_zm get "dirty"}) then { call earthworks_fnc_zeusUpdate };
private _day = earthworks_daylight;
{
    _x params ["_unit", "_pos", "_dir"];
    private _col = (switch (side group _unit) do {
        case west: { [[0.4, 0.7, 1], [0, 0.12, 0.55]] };
        case east: { [[1, 0.35, 0.3], [0.55, 0, 0]] };
        default { [[0.4, 1, 0.45], [0, 0.3, 0.02]] };
    }) select _day;
    private _a = ASLToAGL (_pos vectorAdd [0, 0, 1.75]);
    private _b = _a vectorAdd [2.2 * sin _dir, 2.2 * cos _dir, 0];
    drawIcon3D ["\a3\ui_f\data\map\vehicleicons\iconman_ca.paa", _col + [1], _a, 0.75, 0.75, _dir - getDirVisual curatorCamera];
    drawLine3D [_a, _b, _col + [1], 10];
    { drawLine3D [_b, _a vectorAdd [1.6 * sin (_dir + _x), 1.6 * cos (_dir + _x), 0], _col + [1], 10] } forEach [-16, 16];
    drawLine3D [ASLToAGL ((getPosASLVisual _unit) vectorAdd [0, 0, 1]), _a, _col + [0.35], 2];
} forEach (earthworks_zm get "plan");