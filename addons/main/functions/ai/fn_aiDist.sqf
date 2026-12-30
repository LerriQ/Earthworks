/*
 * earthworks_fnc_aiDist  (every machine)
 * The shortest ways from one point of the net (earthworks_fnc_aiGraph) to all others. Kept as long as the net itself:
 * a whole squad asks for the same leader.
 * Params: index of the point   Returns: [metres to every point (1e9 = no way), the point before it]
 */
private _src = _this;
private _have = earthworks_aiDists get _src;
if (!isNil "_have") exitWith { _have };
earthworks_aiGraph params ["_pos", "_adj"];
private _dist = _pos apply { 1e9 }; private _prev = _pos apply { -1 };
_dist set [_src, 0];
private _queue = [_src]; private _q = 0;
while { _q < count _queue } do {
    private _a = _queue#_q; _q = _q + 1;
    private _da = _dist#_a;
    {
        _x params ["_b", "_l"];
        if (_da + _l < (_dist#_b) - 0.01) then { _dist set [_b, _da + _l]; _prev set [_b, _a]; _queue pushBack _b };
    } forEach (_adj#_a);
};
_have = [_dist, _prev];
earthworks_aiDists set [_src, _have];
_have
