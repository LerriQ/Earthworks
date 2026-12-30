/*
 * earthworks_fnc_createPiece  (server)
 * Creates one trench model, textured like the ground it sits in.
 * Params: [piece name, [origin ASL, heading, up], use this object instead of a new one (editor)]
 */
params ["_name", "_pose", ["_o", objNull]];
_pose params ["_pos", "_dir", "_up"];
private _new = isNull _o;
if (_new) then {
    private _looks = (earthworks_pieces get _name) get "looks";
    // the place decides which look it gets, so that it comes back the same after loading or repairing
    private _class = if (_looks isEqualTo []) then { (earthworks_pieces get _name) get "object" } else { _looks select (floor (abs ((_pos#0) * 1.37 + (_pos#1) * 2.11) mod count _looks)) };
    if (_name in ["ramp", "exit"]) then {        // another trench right beside it?
        private _cut = [_pose] call earthworks_fnc_rampCut;
        if (_cut > 0) then { _class = _class + "_" + str _cut };
    };
    _o = createVehicle [_class, ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
};
_o setVariable ["earthworks_piece", _name];
_o allowDamage false;
if (_new) then { _o addEventHandler ["Deleted", { [_this#0, 0] call earthworks_fnc_digPiece; [_this#0, false] call earthworks_fnc_clearGround; [_this#0, false] call earthworks_fnc_pieceProps }] };      // e.g. removed by Zeus: close the hole
_o setVectorDirAndUp [([_dir, _up] call earthworks_fnc_basis)#1, _up];
_o setPosWorld _pos;
private _ground = surfaceTexture [_pos#0, _pos#1];
_o setObjectTextureGlobal [0, _ground];
_o setObjectTextureGlobal [1, [_pos] call earthworks_fnc_soilTexture];
if (is3DEN) then { [_o] call earthworks_fnc_groundPiece };      // moved: its banks need the picture of the new place
_o
