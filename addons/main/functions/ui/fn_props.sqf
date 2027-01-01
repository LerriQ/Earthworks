/*
 * earthworks_fnc_props  (client, every 0.4 s from earthworks_fnc_siteVisuals)
 * The things that only make a finished position look lived in: props[] in buildables.hpp, for hideouts props[] of the piece
 * (tools/gen_hideouts.py). Local simple objects: no network, the same for players who join later, and the path planning
 * of the AI on the server never hears of them.
 * Entry: [class, offset, heading, pitch, tag, size, material]. Pitch 90 = a sheet that hangs on a wall, its offset is then its middle.
 * Tag 1 = shows the map of this terrain, 2 = on its first screen. Then the material: data\prop_*.rvmat of earthworks_trenches
 * (the materials of the game are made for daylight, in a dark room by day they glow).
 * earthworks_deco: [[root, [objects]], ...]
 */
private _eye = positionCameraToWorld [0, 0, 0];
// below the ground nobody sees them from far away
private _reach = { [300, 60] select ((_this getVariable ["earthworks_links", -1]) isEqualType []) };
earthworks_deco = earthworks_deco select {
    _x params ["_root", "_list"];
    private _keep = !isNull _root && {_root getVariable ["earthworks_built", false]} && {_root distance2D _eye < 1.1 * (_root call _reach)};
    if (!_keep) then { { deleteVehicle _x } forEach _list };
    _keep
};
private _have = earthworks_deco apply { _x#0 };
{
    private _root = _x;
    if (!isNull _root && {_root getVariable ["earthworks_built", false]} && {_root distance2D _eye < _root call _reach} && {!(_root in _have)}) then {
        private _def = earthworks_defs getOrDefault [_root getVariable ["earthworks_def", ""], createHashMap];
        private _props = (_def getOrDefault ["props", []]) + ((earthworks_pieces getOrDefault [_def getOrDefault ["piece", ""], createHashMap]) getOrDefault ["props", []]);
        private _pose = _root getVariable ["earthworks_pose", []];
        private _plants = _def getOrDefault ["plants", []];
        if ((_props isEqualTo [] && {_plants isEqualTo []}) || {_pose isEqualTo []}) then { continue };
        _pose params ["_pos", "_dir", "_up"];
        if (_plants isNotEqualTo []) then { earthworks_deco pushBack [_root, ([_def, _pos, _dir, _up, _root] call earthworks_fnc_plantSite) apply { _x#0 }]; continue };
        private _basis = [_dir, _up] call earthworks_fnc_basis;
        earthworks_deco pushBack [_root, _props apply {
            _x params ["_class", "_offset", "_pdir", ["_pitch", 0], ["_tag", 0], ["_size", 1], ["_mat", ""]];
            private _h = if (_pitch == 0) then { _size * (([_class] call earthworks_fnc_classInfo)#0) } else { 0 };
            private _wp = [_pos, _basis, _offset vectorAdd [0, 0, _h]] call earthworks_fnc_toWorld;
            private _o = createSimpleObject [_class, _wp, true];
            private _f = ((_basis#1) vectorMultiply cos _pdir) vectorAdd ((_basis#0) vectorMultiply sin _pdir);
            _o setVectorDirAndUp [(_f vectorMultiply cos _pitch) vectorAdd (_up vectorMultiply sin _pitch), (_up vectorMultiply cos _pitch) vectorDiff (_f vectorMultiply sin _pitch)];
            _o setPosWorld _wp;
            if (_size != 1) then { _o setObjectScale _size };
            if ("Box_" in _class) then { _o setObjectTexture [0, "#(argb,8,8,3)color(0,0,0,0,CA)"] };       // no writing of one army
            if (_mat != "") then { _o setObjectMaterial [[0, 1] select ("Box_" in _class), "\z\earthworks\addons\trenches\data\prop_" + _mat + ".rvmat"] };
            if (_tag > 0) then {
                private _map = getText (configFile >> "CfgWorlds" >> worldName >> "pictureMap");
                if (_map != "") then { _o setObjectTexture [_tag - 1, _map] };
            };
            _o
        }];
    };
} forEach earthworks_sites;
