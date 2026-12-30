/*
 * earthworks_fnc_grassKinds - what grows on a surface such as "#GdtStratisDryGrass": [[model, share, smallest, largest size], ...]
 * Read from the map's own configuration, so that every map gets its own grass.
 */
params ["_surface"];
private _have = earthworks_plantKinds get _surface;
if (!isNil "_have") exitWith { _have };
private _list = [];
private _char = configFile >> "CfgSurfaceCharacters" >> getText (configFile >> "CfgSurfaces" >> (_surface select [1]) >> "character");
if (isClass _char) then {
    private _shares = getArray (_char >> "probability");
    {
        private _cfg = configFile >> "CfgWorlds" >> worldName >> "Clutter" >> _x;
        private _model = getText (_cfg >> "model");
        if (_model != "") then {
            if (_model select [0, 1] == "\") then { _model = _model select [1] };
            if !(".p3d" in toLowerANSI _model) then { _model = _model + ".p3d" };
            _list pushBack [_model, _shares param [_forEachIndex, 0], getNumber (_cfg >> "scaleMin") max 0.3, getNumber (_cfg >> "scaleMax") max 0.3];
        };
    } forEach getArray (_char >> "names");
};
earthworks_plantKinds set [_surface, _list];
_list
