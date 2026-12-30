/*
 * earthworks_fnc_updateCover  (server)
 * Rebuilds the ground tiles of the given cells and sends them to everybody (JIP safe).
 * Work is queued and done within 5 ms per frame: opening one piece touches the same cells
 * several times, now each is built once. The ground moves when all its tiles are in place.
 * Params: [cells [[ix, iy], ...], changed vertices [[ix, iy], ...]]
 */
params ["_cellKeys", "_vertKeys"];
{ earthworks_coverQueue set [_x, true] } forEach _cellKeys;
{ earthworks_vertQueue set [_x, true] } forEach _vertKeys;
if (earthworks_coverBusy || {!isNil "earthworks_batch"}) exitWith {};
earthworks_coverBusy = true;
[{
    if ([0.005] call earthworks_fnc_coverRun) then { [_this#1] call CBA_fnc_removePerFrameHandler };
}, 0] call CBA_fnc_addPerFrameHandler;