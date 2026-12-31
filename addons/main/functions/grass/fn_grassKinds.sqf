/*
 * earthworks_fnc_grassKinds - what grows on a surface such as "#GdtStratisDryGrass": [[model, share, smallest, largest size], ...]
 * Read from the map's own configuration, so that every map gets its own grass.
 * As the game's grass no plant has a body, as an object some of the old ones (Sahrani, Rahmadi) do: they stop bullets and sight.
 * Such a plant is never used. For the known ones there is a twin or a plant that looks
 * much like it on the same ground (compared in pictures), others are left out.
 */
params ["_surface"];
private _have = earthworks_plantKinds get _surface;
if (!isNil "_have") exitWith { _have };
private _list = [];
if (isNil "earthworks_plantBodies") then { earthworks_plantBodies = createHashMap };         // model -> does it stop bullets or sight?
private _solid = {          // params: model
    private _known = earthworks_plantBodies get _this;
    if (!isNil "_known") exitWith { _known };
    private _at = getPosASL player; _at set [2, (_at#2) + 200];
    private _o = createSimpleObject [_this, _at, true];
    (0 boundingBoxReal _o) params ["_lo", "_hi"];
    private _res = false;
    {
        private _lod = _x;
        for "_a" from 0 to 135 step 45 do {
            private _d = [sin _a, cos _a, 0]; private _s = [cos _a, -(sin _a), 0];
            {
                _x params ["_z", "_side"];
                private _q = (_o modelToWorldWorld [0, 0, (_lo#2) + _z * ((_hi#2) - (_lo#2))]) vectorAdd (_s vectorMultiply _side);
                if ((lineIntersectsSurfaces [_q vectorAdd (_d vectorMultiply 3), _q vectorDiff (_d vectorMultiply 3), player, objNull, true, 3, _lod, "NONE"]) findIf { (_x#2) isEqualTo _o || {(_x#3) isEqualTo _o} } >= 0) exitWith { _res = true };
            } forEach [[0.2, 0], [0.5, 0], [0.8, 0], [0.3, 0.3], [0.3, -0.3], [0.6, 0.15], [0.6, -0.15]];
            if (_res) exitWith {};
        };
        if (_res) exitWith {};
    } forEach ["FIRE", "VIEW"];
    deleteVehicle _o;
    earthworks_plantBodies set [_this, _res];
    _res
};
private _char = configFile >> "CfgSurfaceCharacters" >> getText (configFile >> "CfgSurfaces" >> (_surface select [1]) >> "character");
if (isClass _char) then {
    private _shares = getArray (_char >> "probability");
    {
        private _cfg = configFile >> "CfgWorlds" >> worldName >> "Clutter" >> _x;
        private _model = getText (_cfg >> "model");
        if (_model != "") then {
            if (_model select [0, 1] == "\") then { _model = _model select [1] };
            if !(".p3d" in toLowerANSI _model) then { _model = _model + ".p3d" };
            _model = toLowerANSI _model;
            private _grow = 1;
            if (_model call _solid) then {
                private _twin = [
                    ["ca\plants\clutter_grass_general.p3d", "ca\plants\clutter_grass_long.p3d", 0.8],
                    ["ca\plants\clutter_grass_desert.p3d", "a3\plants_f\clutter\c_grassgreen_groupsoft.p3d", 1],
                    ["ca\plants\clutter_grass_sevenbaeuty.p3d", "ca\plants\clutter_grass_yellow.p3d", 1],
                    ["ca\plants\clutter_grass_flowers.p3d", "ca\plants_e2\clutter\c_summer_flowers.p3d", 1],
                    ["ca\plants\clutter_white_flower.p3d", "ca\plants_e2\clutter\c_summer_white_flower.p3d", 1],
                    ["ca\plants\clutter_forest_fern.p3d", "ca\plants_e2\clutter\c_ferntall_summer.p3d", 0.7]
                ] select { (_x#0) == _model };
                _model = if (_twin isEqualTo [] || {!fileExists (_twin#0#1)} || {(_twin#0#1) call _solid}) then { "" } else { _grow = _twin#0#2; _twin#0#1 };
            };
            // (what is left out keeps its share: fewer plants there instead of other ones)
            if (_model != "") then { _list pushBack [_model, _shares param [_forEachIndex, 0], _grow * (getNumber (_cfg >> "scaleMin") max 0.3), _grow * (getNumber (_cfg >> "scaleMax") max 0.3)] };
        };
    } forEach getArray (_char >> "names");
};
earthworks_plantKinds set [_surface, _list];
_list
