/*
 * earthworks_fnc_vertHeight  (server) - height of a terrain vertex without our own digging
 * As long as one of our trenches uses it, that is the height from before. Otherwise it is as it is now: other mods and
 * missions dig as well (craters, their own trenches), and what they made must not be written over with an older height.
 * Params: [ix, iy]
 */
private _v = earthworks_verts getOrDefault [_this, []];
if (_v isNotEqualTo [] && {count (_v#1) > 0}) exitWith { _v#0 };
private _now = getTerrainHeight [(_this#0) * earthworks_cellSize, (_this#1) * earthworks_cellSize];
// (read back and written again and again a height would drift by millimetres)
private _was = earthworks_base getOrDefault [_this, 1e9];
if (abs (_was - _now) < 0.05) exitWith { _was };
earthworks_base set [_this, _now];
_now
