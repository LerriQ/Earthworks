/*
 * earthworks_fnc_classInfo
 * [height of the model centre above the ground, bounding box min, max] for a class (cached).
 */
params ["_class"];
private _info = earthworks_offsets get _class;
if (!isNil "_info") exitWith { _info };
private _o = _class createVehicleLocal [0, 0, 0];
_o enableSimulation false;
_o setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
_o setPosASL [0, 0, 500];
private _h = (getPosWorld _o)#2 - 500;
private _bb = 0 boundingBoxReal _o;
deleteVehicle _o;
_info = [_h, _bb#0, _bb#1];
earthworks_offsets set [_class, _info];
_info
