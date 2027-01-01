/* earthworks_fnc_wheelScroll  (client) - mouse wheel over a segment with several versions: the next one. Params: [display, up (> 0) or down] */
params ["_d", "_z"];
private _i = _d getVariable ["earthworks_hover", -1];
private _same = if (_i < 0) then { [] } else { (((_d getVariable "earthworks_items") select _i)#5) param [2, []] };
if (count _same > 1) then {
    private _n = count _same;
    private _key = (earthworks_versions get (_same#0))#1#0;
    private _at = 0 max (_same find (earthworks_wheelVer getOrDefault [_key, ""]));
    earthworks_wheelVer set [_key, _same#((_at + ([1, -1] select (_z > 0)) + _n) mod _n)];
    [_d, earthworks_wheelCat] call earthworks_fnc_wheelFill;
};
