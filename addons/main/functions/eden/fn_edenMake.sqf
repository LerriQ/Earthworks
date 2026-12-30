/*
 * earthworks_fnc_edenMake  (editor) - one step in the history: these objects take the place of another one
 * Params: [object that goes, [[class, origin ASL, heading, up, simulated?, simple object?], ...], name of their layer]
 */
// (the code in the history gets no parameters)
earthworks_edenJob = _this;
collect3DENHistory {
    earthworks_edenJob params ["_e", "_make", "_name"];    delete3DENEntities [_e];
    private _new = [];
    {
        _x params ["_class", "_pos", "_d", "_u", "_live", ["_simple", false]];
        private _o = create3DENEntity ["Object", _class, ASLToAGL _pos, true];
        if (!isNull _o) then {
            [_o, _pos, (_d + 360) mod 360, _u] call earthworks_fnc_edenSet;
            if (!_live) then { _o set3DENAttribute ["enableSimulation", false] };
            if (_simple) then { _o set3DENAttribute ["objectIsSimple", true] };
            _new pushBack _o;
        };
    } forEach _make;
    if (count _new > 1) then {
        private _layer = -1 add3DENLayer _name;
        { _x set3DENLayer _layer } forEach _new;
    };
    set3DENSelected _new;
};
