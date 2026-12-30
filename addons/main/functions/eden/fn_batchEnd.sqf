/*
 * earthworks_fnc_batchEnd  (server, or the editor) - after many sections were built or removed at once
 * While earthworks_batch exists, nodes and ground tiles only take notes. Now each is done once, without a pause.
 */
private _nodes = earthworks_batch select { !isNull _x };
// an earth wall may have room for a ramp now
{
    if (!isNull _x && {(([_x, "earthworks_cap", ["", []]] call earthworks_fnc_nodeGet)#0) == "end"}) then {
        (_x getVariable "earthworks_capObj") set [1, []];
        _nodes pushBackUnique _x;
    };
} forEach earthworks_nodes;
{ [_x] call earthworks_fnc_updateNode } forEach _nodes;
earthworks_batch = nil;
[] call earthworks_fnc_rampFit;
[1e6] call earthworks_fnc_coverRun;