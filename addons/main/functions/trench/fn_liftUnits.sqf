/*
 * earthworks_fnc_liftUnits  (every machine, event) - a bank of earth just appeared: people who stood
 * there end up on top of it instead of inside. Params: [position ASL, radius]
 */
params ["_pos", "_radius"];
{
    if (local _x && {vehicle _x == _x} && {alive _x}) then {
        private _p = getPosASL _x;
        private _ground = _p call earthworks_fnc_origHeight;
        private _hits = lineIntersectsSurfaces [[_p#0, _p#1, _ground + 0.75], [_p#0, _p#1, _ground - 0.4], _x, objNull, true, 4, "ROADWAY", "NONE"];
        private _i = _hits findIf { (_x#2) isKindOf "earthworks_model_base" || {isSimpleObject (_x#2)} };
        if (_i >= 0) then {
            private _z = (_hits select _i)#0#2;
            if (_z - (_p#2) > 0.06 && {_z - (_p#2) < 0.9}) then { _x setPosASL [_p#0, _p#1, _z + 0.03] };
        };
    };
} forEach ((ASLToAGL _pos) nearEntities ["CAManBase", _radius]);
