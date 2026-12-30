/*
 * earthworks_fnc_clearGround  (server)
 * Hides bushes, trees and stones inside a trench model; undo when it is filled in. (Grass: functions\grass.)
 * Also lays flat invisible discs (vanilla grass cutters) over it at the old ground level. AI path planning
 * takes them for ground: without them soldiers next to a trench see the lowered terrain below the tiles
 * and make long detours (measured on a dedicated server: 6 s instead of 3 s for the same 10 m).
 * Params: [object, clear?]
 */
params ["_obj", "_clear"];
// how close to the corridor something is in the way: bushes are wide
private _limit = { [1.4, 2.2] select (((getModelInfo _this)#0) select [0, 2] == "b_") };
if (_clear) then {
    private _piece = earthworks_pieces get (_obj getVariable "earthworks_piece");
    private _corr = [_obj, _piece get "corridor"] call earthworks_fnc_worldCorridors;
    private _rooms = [_obj, _piece get "rooms"] call earthworks_fnc_worldCorridors;
    private _hide = (nearestTerrainObjects [_obj, ["TREE", "SMALL TREE", "BUSH", "ROCK", "ROCKS"], 14, false]) select {
        private _p = getPosWorld _x;
        !isObjectHidden _x && {
            ([_p#0, _p#1, _corr] call earthworks_fnc_corridorDist) < (_x call _limit)
            // over a room only what has its roots in there, the rest helps to hide it
            || {_rooms isNotEqualTo [] && {([_p#0, _p#1, _rooms] call earthworks_fnc_corridorDist) < 0.3}}
        }
    };
    { _x hideObjectGlobal true; earthworks_hidden pushBackUnique _x } forEach _hide;
    if (is3DEN) exitWith {};            // (in the editor people would be placed on them)
    private _discs = []; private _done = [];
    {
        _x params ["_ax", "_ay", "_dx", "_dy", "_l2"];
        private _n = 1 max round (sqrt _l2 / 2.5);
        for "_i" from 0 to _n do {
            private _q = [_ax + _dx * _i / _n, _ay + _dy * _i / _n];
            if (_done findIf { _x distance2D _q < 1.7 } < 0) then {
                _done pushBack _q;
                private _c = createVehicle ["Land_ClutterCutter_medium_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
                _c setPosASL [_q#0, _q#1, _q call earthworks_fnc_origHeight];
                _discs pushBack _c;
            };
        };
    } forEach (_corr + _rooms);
    _obj setVariable ["earthworks_discs", _discs];
} else {
    private _discs = _obj getVariable "earthworks_discs";
    if (isNil "_discs") exitWith {};                    // done already
    _obj setVariable ["earthworks_discs", nil];
    { deleteVehicle _x } forEach _discs;
    // only show what no other trench needs hidden
    earthworks_hidden = earthworks_hidden select {
        private _o = _x;
        private _p = getPosWorld _o;
        private _r = _o call _limit;
        private _keep = (values earthworks_dug) findIf { ([_p#0, _p#1, _x#1] call earthworks_fnc_corridorDist) < _r || {(_x#4) isNotEqualTo [] && {([_p#0, _p#1, _x#4] call earthworks_fnc_corridorDist) < 0.3}} } >= 0;
        if (!_keep) then { _o hideObjectGlobal false };
        _keep
    };
};
