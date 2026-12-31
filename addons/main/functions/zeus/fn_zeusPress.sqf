/* earthworks_fnc_zeusPress  (button of the window, event) - Params: [control] */
params ["_ctrl"];
private _disp = ctrlParent _ctrl;
private _idc = ctrlIDC _ctrl;
switch (true) do {
    case (_idc < 20): { earthworks_zm set ["dir", _ctrl getVariable "earthworks_dir"] };
    case (_idc in [30, 31, 32]): {
        private _side = _ctrl getVariable "earthworks_side"; private _all = +(earthworks_zm get "sides");
        if (_side in _all) then { _all = _all - [_side] } else { _all pushBack _side };
        earthworks_zm set ["sides", _all];
    };
    case (_idc in [35, 36]): { earthworks_zm set ["around", _idc == 36] };
    case (_idc in [42, 43, 44]): { earthworks_zm set ["under", _idc - 42] };
    case (_idc == 41): { earthworks_zm set ["quick", !(earthworks_zm get "quick")] };         // the text beside the checkbox
    case (_idc == 60): {
        private _plan = earthworks_zm get "plan";
        if (_plan isEqualTo []) exitWith {};
        [_plan, earthworks_zm get "quick"] call earthworks_fnc_manOrder;
        earthworks_zeusLast = ["dir", "space", "quick", "radius", "under"] apply { earthworks_zm get _x };
        [_plan, count (earthworks_zm get "men")] call earthworks_fnc_zeusDone;
        _disp closeDisplay 1;
    };
    default { _disp closeDisplay 2 };
};
earthworks_zm set ["dirty", true];