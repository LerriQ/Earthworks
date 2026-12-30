/*
 * earthworks_fnc_savePack  (server) - everything that is built or begun, as numbers and text only
 * Places are text: a save only keeps six digits of a number, that is ten centimetres on a large map. Sides are text as well.
 * Returns: [1, nodes [[position, base heading, side, level], ...], buildings (see below), removed radios [[position, side, supplies], ...]]
 */
if (earthworks_saveLater isNotEqualTo []) then { call earthworks_fnc_saveGuns };        // (saved in the first seconds)
private _text = { _this apply { _x toFixed 3 } };
private _nodes = earthworks_nodes select { !isNull _x };
private _sites = earthworks_sites select { !isNull _x };
[
    1,
    _nodes apply {
        (_x getVariable "earthworks_node") params ["_at", "_base", "_side", ["_level", 0]];
        [_at call _text, _base toFixed 3, str _side, _level]
    },
    _sites apply {
        private _root = _x;
        (_root getVariable "earthworks_pose") params ["_at", "_dir", "_up"];
        private _p = _root getVariable ["earthworks_progress_srv", _root getVariable ["earthworks_progress", 0]];
        // trench sections: which end at which node, and in which of its 12 directions
        private _links = [];
        {
            private _node = _x; private _n = _nodes find _node;
            private _arm = if (_n < 0) then { -1 } else { ([_node, "earthworks_arms", []] call earthworks_fnc_nodeGet) findIf { _x isEqualTo _root } };
            if (_arm >= 0) then { _links pushBack [_forEachIndex, _n, _arm] };
        } forEach (_root getVariable ["earthworks_links", []]);
        // nets and sandbags on a section
        private _on = _root getVariable ["earthworks_on", []];
        if (_on isNotEqualTo []) then { _on = [_sites find (_on#0), _on#1] };
        // parts that were shot to pieces or carried away, and guns: somebody may have moved them
        private _gone = []; private _guns = [];
        if (_p >= 1 && {_on isEqualTo []} && {isNil { _root getVariable "earthworks_links" }}) then {
            {
                // (the community version takes a gun over as soon as somebody garrisons it, and brings it back itself)
                if (isNull _x || {!alive _x} || {(_x getVariable ["A3A_vehID", -1]) isNotEqualTo -1}) then { _gone pushBack _forEachIndex } else {
                    if (_x isKindOf "StaticWeapon") then { _guns pushBack [_forEachIndex, (getPosWorld _x) call _text, vectorDir _x, vectorUp _x] };
                };
            } forEach (_root getVariable ["earthworks_parts", []]);
        };
        [
            _root getVariable "earthworks_def", [_at call _text, _dir toFixed 3, _up], str (_root getVariable ["earthworks_side", sideUnknown]), _p,
            _links, _on, _gone, _guns,
            _root getVariable ["earthworks_supply", -1], _root getVariable ["earthworks_paid", 0], _sites find (_root getVariable ["earthworks_fob", objNull]),
            _root getVariable ["earthworks_deploySide", ""], _root getVariable ["earthworks_deployName", ""]
        ]
    },
    earthworks_oldFobs apply { [(_x#0) call _text, str (_x#1), _x#2] }
]
