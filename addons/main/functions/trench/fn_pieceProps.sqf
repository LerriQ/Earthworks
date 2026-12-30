/*
 * earthworks_fnc_pieceProps  (server) - what belongs to a finished section besides its model: places for soldiers.
 * CBA_BuildingPos is an invisible object with one building position: garrison tools (LAMBS, Zeus Enhanced,
 * CBA) find it and send or put soldiers there. They hang on the model object and disappear with it.
 * Params: [model object, there?]
 */
params ["_obj", "_on"];
if (is3DEN) exitWith {};
private _have = _obj getVariable ["earthworks_props", []];
if (_on isEqualTo (_have isNotEqualTo [])) exitWith {};
if (!_on) exitWith {
    { deleteVehicle _x } forEach _have;
    _obj setVariable ["earthworks_props", []];
};
private _piece = earthworks_pieces get (_obj getVariable ["earthworks_piece", ""]);
private _pos = getPosWorld _obj;
private _basis = [vectorDir _obj vectorCrossProduct vectorUp _obj, vectorDir _obj, vectorUp _obj];
_obj setVariable ["earthworks_props", (_piece get "places") apply {
    _x params ["_px", "_py", "_dir", ["_h", -(_piece get "depth")]];
    private _p = [_pos, _basis, [_px, _py, _h + 0.06]] call earthworks_fnc_toWorld;
    private _o = createVehicle ["CBA_BuildingPos", ASLToAGL _p, [], 0, "CAN_COLLIDE"];
    _o setDir (getDir _obj + _dir);
    _o setPosASL _p;
    _o
}];
