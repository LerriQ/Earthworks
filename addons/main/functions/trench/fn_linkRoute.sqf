/*
 * earthworks_fnc_linkRoute - the trench sections of one way between two nodes
 * Params: [[position ASL, node or objNull, base heading] of both ends, way (see earthworks_fnc_linkWays), earthworks_lengths or earthworks_tunnelLengths]
 * Returns: [[origin ASL, heading, up, ends, definition id], ...], ends as in earthworks_fnc_trenchSpan, a new node also
 *          has its base heading there
 */
params ["_ea", "_eb", "_way", ["_lengths", earthworks_lengths]];
_way params ["", "_pts", "_ns"];
_ea params ["_a", "_na", "_baseA"]; _eb params ["_b", "_nb", "_baseB"];
private _heads = []; for "_i" from 0 to (count _ns - 1) do { _heads pushBack ((_pts#_i) getDir (_pts#(_i + 1))) };
// all nodes on the way: [position ASL, node or objNull, base heading]
private _all = [[_a, _na, _baseA]];
{
    private _n = _x; private _p = _pts#_forEachIndex; private _q = _pts#(_forEachIndex + 1); private _h = _heads#_forEachIndex;
    for "_i" from 1 to _n do {
        if (_i == _n && {_forEachIndex == count _ns - 1}) exitWith { _all pushBack [_b, _nb, _baseB] };
        private _c = [(_p#0) + ((_q#0) - (_p#0)) * _i / _n, (_p#1) + ((_q#1) - (_p#1)) * _i / _n];
        _c pushBack (_c call earthworks_fnc_origHeight);
        private _base = _h;
        if (_i == _n) then {        // a corner lies half way between what both legs want
            private _off = (_heads#(_forEachIndex + 1)) - _h + 720;
            _base = _h + (_off - 30 * round (_off / 30)) / 2;
        };
        _all pushBack [_c, objNull, _base];
    };
} forEach _ns;
private _out = [];
for "_i" from 0 to (count _all - 2) do {
    (_all#_i) params ["_p", "_n1", "_b1"]; (_all#(_i + 1)) params ["_q", "_n2", "_b2"];
    private _fit = [_p distance2D _q, _lengths] call earthworks_fnc_fitLength;
    if (_fit isEqualTo []) exitWith { _out = [] };
    private _h = _p getDir _q;
    _out pushBack (([_fit#2, _p, _q, false] call earthworks_fnc_sectionPose) + [[[1, _p, _n1, _h, _b1], [0, _q, _n2, (_h + 180) mod 360, _b2]], _fit#1]);
};
_out
