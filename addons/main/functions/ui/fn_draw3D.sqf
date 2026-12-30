/* earthworks_fnc_draw3D  (client, every frame) - construction outlines and the placement preview */
if (earthworks_placing) then {
    private _ok = (earthworks_pl get "reason") == "";
    // in sunlight bright colours turn white, in the dark deep ones cannot be seen
    private _col = [[[1, 0.25, 0.15, 1], [0.3, 1, 0.35, 1]], [[0.5, 0, 0, 1], [0, 0.3, 0.01, 1]]] select earthworks_daylight select _ok;
    { drawLine3D [ASLToAGL (_x#0), ASLToAGL (_x#1), _col, 8] } forEach (earthworks_pl getOrDefault ["outline", []]);
    {   // nodes where a trench can go on
        _x params ["_at", "_ways", "_chosen"];
        private _c = [[0.35, 0.8, 1, 0.9], [1, 1, 1, 1]] select _chosen;
        drawIcon3D ["\a3\ui_f\data\map\groupicons\selector_selectable_ca.paa", _c, _at, [0.8, 1.3] select _chosen, [0.8, 1.3] select _chosen, 0];
        { drawLine3D [_x#0, _x#1, _c, 6] } forEach _ways;
    } forEach (earthworks_pl getOrDefault ["marks", []]);
};
if (!(earthworks_set_outline || earthworks_set_label) || {isNil "earthworks_visible"}) exitWith {};
private _amber = [[1, 0.72, 0.2], [0.7, 0.32, 0.01]] select earthworks_daylight;
{
    private _root = _x#1;
    if (!isNull _root) then {
        private _def = earthworks_defs get (_root getVariable ["earthworks_def", ""]);
        private _pose = _root getVariable ["earthworks_pose", []];
        if (!isNil "_def" && {_pose isNotEqualTo []}) then {
            private _lines = [[], _root getVariable "earthworks_outline"] select earthworks_set_outline;
            if (isNil "_lines") then {
                _lines = [_def, _pose#0, _pose#1, _pose#2, _root getVariable "earthworks_side", _root getVariable ["earthworks_upClass", ["", 0]]] call earthworks_fnc_outline;
                _root setVariable ["earthworks_outline", _lines];
            };
            private _p = _root getVariable ["earthworks_progress", 0];
            private _a = linearConversion [15, 45, _x#0, 0.85, 0.15, true];
            { drawLine3D [ASLToAGL (_x#0), ASLToAGL (_x#1), _amber + [_a], 4] } forEach _lines;
            private _at = ASLToAGL ((_pose#0) vectorAdd [0, 0, 1.3]);
            if (earthworks_set_label) then { drawIcon3D ["", [1, 0.85, 0.5, _a], _at, 0, 0, 0, format ["%1  %2%3", _def get "name", round (_p * 100), "%"], 2, 0.032, "RobotoCondensedBold", "center"] };
        };
    };
} forEach earthworks_visible;
