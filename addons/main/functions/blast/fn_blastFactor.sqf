/*
 * earthworks_fnc_blastFactor
 * How much of the damage from an explosion (or its fragments) gets through to a man: 0 .. 1
 * The damage event does not say which explosion it belongs to. So of all explosions of this kind in the
 * last moments the one that sees most of him counts: in doubt the damage stays.
 * Params: [unit, ammo class; "" = unknown, any explosion, he was thrown about by the blast]
 */
params ["_unit", "_ammo", ["_thrown", false]];
private _any = _thrown || {_ammo == ""} || {_ammo call earthworks_fnc_blastReach < 0};
private _now = _any && !_thrown;        // fragments: where he is when they hit. Blast: where he was when it went off
private _key = hashValue _unit;
private _best = -1;             // -1 = nothing known
{
    _x params ["_copies", "_age"];
    {
        _x params ["_when", "_whenFrame", "_what", "_pos", "_copy", "_poses", "_seen"];
        // a big explosion can stop the picture for a second: then the frames count, not the time
        if ((time - _when <= _age || {diag_frameNo - _whenFrame < 4}) && {_copy isEqualTo _copies} && {_any || {_what == _ammo}} && {_best < 1}) then {
            (_seen getOrDefault [_key, [-1, 0]]) params ["_frame", "_see"];
            if (_frame != ([0, diag_frameNo] select _now)) then {
                private _pose = if (_now) then { _unit call earthworks_fnc_blastPose } else { _poses getOrDefault [_key, []] };
                // not near a trench, or not in it (-1): nothing protects him
                _see = if (_pose isEqualTo []) then { 1 } else { abs ([_pose, _pos] call earthworks_fnc_blastSight) };
                _seen set [_key, [[0, diag_frameNo] select _now, _see]];
            };
            _best = _best max _see;
        };
    } forEach earthworks_blastLog;
    if (_best >= 0) exitWith {};
} forEach ([[[false, 0.3], [false, 1], [true, 1]], [[false, 1.2], [true, 1.2]]] select _any);     // fragments need time to fly
if (_best < 0) then { 1 } else { _best }