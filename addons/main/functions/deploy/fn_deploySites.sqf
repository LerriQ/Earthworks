/*
 * earthworks_fnc_deploySites - finished hideouts to which this side can travel: deploy = 1 in their definition.
 * The side that built it, or earthworks_deploySide on the site ("ANY", "WEST", ...). Those from the editor belong to nobody
 * and are mostly meant for the enemy: without a choice of the mission maker nobody travels there.
 * Params: [side, true: all of them, whoever they belong to]
 */
params ["_side", ["_all", false]];
earthworks_sites select {
    !isNull _x && {((earthworks_defs getOrDefault [_x getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["deploy", 0]) > 0}
    // (the server keeps its own copy, see earthworks_fnc_nodeSet)
    && {_x getVariable ["earthworks_built_srv", _x getVariable ["earthworks_built", false]]} && {
        _all || {
            private _for = _x getVariable "earthworks_deploySide";
            if (isNil "_for") then { (_x getVariable ["earthworks_side", sideUnknown]) == _side } else { _for in ["ANY", str _side] }
        }
    }
}
