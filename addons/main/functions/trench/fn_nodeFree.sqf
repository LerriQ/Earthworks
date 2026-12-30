/*
 * earthworks_fnc_nodeFree
 * Directions (0..11, steps of 30 degrees from the node's base heading) where another section may
 * start: at least 90 degrees from every section that is there already. Params: [node]
 */
params ["_node"];
private _used = [];
{ if (!isNull _x) then { _used pushBack _forEachIndex } } forEach ([_node, "earthworks_arms", []] call earthworks_fnc_nodeGet);
[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11] select {
    private _k = _x;
    _used findIf { private _d = abs (_k - _x); (_d min (12 - _d)) < 3 } < 0
}
