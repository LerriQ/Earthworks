/*
 * earthworks_fnc_rampFit  (server, or the editor) - a trench was dug or filled in: ramps nearby may need another model (earthworks_fnc_rampCut)
 * Only what is seen changes, the hole and the way out stay the same. Params: [position, "" = every ramp there is]
 */
params [["_at", ""]];
private _swap = {       // params: model there now, piece, pose, stage. Returns the new model, or objNull when the old one is right
    params ["_old", "_name", "_pose", "_stage"];
    private _cut = [_pose] call earthworks_fnc_rampCut;
    if (typeOf _old == "earthworks_trench_" + _name + (["_" + str _cut, ""] select (_cut == 0))) exitWith { objNull };
    private _new = [_name, _pose] call earthworks_fnc_createPiece;
    [_new, true] call earthworks_fnc_clearGround;
    [_new, _stage] call earthworks_fnc_digPiece;
    [_old, 0] call earthworks_fnc_digPiece;
    [_old, false] call earthworks_fnc_clearGround;
    if (is3DEN) then { deleteVehicle _old } else { [{ deleteVehicle _this }, _old, 0.5] call CBA_fnc_waitAndExecute };
    _new
};
{
    private _node = _x;
    if (isNull _node || {_at isEqualType [] && {_node distance2D _at > 14}}) then { continue };
    ([_node, "earthworks_cap", ["", []]] call earthworks_fnc_nodeGet) params ["_kind", "_pose"];
    if (_kind != "ramp") then { continue };
    (_node getVariable ["earthworks_capObj", [objNull, []]]) params ["_old", "_key"];
    if (isNull _old) then { continue };
    private _stage = 0;
    { if (!isNull _x && {_x getVariable ["earthworks_open", false]}) then { _stage = _stage max (_x getVariable ["earthworks_stage", 0]) } } forEach ([_node, "earthworks_arms", []] call earthworks_fnc_nodeGet);
    private _new = [_old, "ramp", _pose, _stage] call _swap;
    if (!isNull _new) then { _node setVariable ["earthworks_capObj", [_new, _key]] };
} forEach +earthworks_nodes;
// ways out that somebody placed (in the editor the object of the mission maker is the model: it stays)
{
    if (isNull _x || {_at isEqualType [] && {_x distance2D _at > 14}} || {!(_x getVariable ["earthworks_open", false])} || {!isNull (_x getVariable ["earthworks_own", objNull])}) then { continue };
    if (((earthworks_defs get (_x getVariable "earthworks_def")) get "piece") != "exit") then { continue };
    private _old = _x getVariable ["earthworks_model", objNull];
    if (isNull _old) then { continue };
    private _new = [_old, "exit", _x getVariable "earthworks_pose", _x getVariable ["earthworks_stage", 0]] call _swap;
    if (!isNull _new) then { _x setVariable ["earthworks_model", _new]; _x setVariable ["earthworks_parts", [_new], true] };
} forEach +earthworks_sites;
