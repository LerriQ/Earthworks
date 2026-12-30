/*
 * earthworks_fnc_groundAgain - the setting was changed: paints everything that is dug, or shows the plain ground textures
 */
if (!hasInterface || {isNil "earthworks_groundAll"} || {earthworks_groundOn isEqualTo earthworks_set_ground}) exitWith {};
earthworks_groundOn = earthworks_set_ground;
{
    [_y#0, _y#7] call earthworks_fnc_groundFree;
    { _x params ["_o"]; if (!isNull _o) then { (getPosWorld _o) params ["_px", "_py"]; _o setObjectMaterial [0, "z\earthworks\addons\trenches\data\ground.rvmat"]; _o setObjectTexture [0, surfaceTexture [_px, _py]] } } forEach (_y#1);
} forEach earthworks_groundAll;
{ deleteVehicle (_x#1) } forEach earthworks_groundBusy;
earthworks_groundAll = createHashMap; earthworks_groundTodo = []; earthworks_groundBusy = []; earthworks_groundNew = []; earthworks_groundWatch = []; earthworks_groundLostKeys = []; earthworks_groundRound = [];
if (!earthworks_set_ground) exitWith {};
{
    {
        _x params ["_tri", "_half", "_lvl", "_mx", "_my"];
        private _s = earthworks_cellSize / (2 ^ _lvl);
        [_y, _s, 0 max (5 min round (4 - (ln _s) / (ln 2))), _mx, _my, _tri == 1 && _half == 1] call earthworks_fnc_groundTile;
    } forEach (_y#1);
} forEach earthworks_cells;
{ [_x] call earthworks_fnc_groundPiece } forEach (allMissionObjects "earthworks_trench_base");
