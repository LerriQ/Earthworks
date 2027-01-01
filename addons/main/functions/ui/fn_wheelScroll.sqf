/* earthworks_fnc_wheelScroll  (client) - mouse wheel over a segment with several versions: the next one. Params: [display, up (> 0) or down] */
params ["_d", "_z"];
private _i = _d getVariable ["earthworks_hover", -1];
private _same = if (_i < 0) then { [] } else { (((_d getVariable "earthworks_items") select _i)#5) param [2, []] };
if (count _same > 1) then {
    private _n = count _same;
    earthworks_wheelVer set [_same#0, ((earthworks_wheelVer getOrDefault [_same#0, 0]) + ([1, -1] select (_z > 0)) + _n) mod _n];
    [_d, earthworks_wheelCat] call earthworks_fnc_wheelFill;
};
