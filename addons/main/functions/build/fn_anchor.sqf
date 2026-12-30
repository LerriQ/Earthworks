/*
 * earthworks_fnc_anchor  (server) - holds a tripod weapon where it is now
 * Loose tripods slide on slopes and are thrown out of trenches and bunkers. The anchor has to be a game
 * logic: AI gunners hardly ever fire a weapon attached to an ordinary object. Params: [weapon]
 */
params ["_o"];
private _wp = getPosWorld _o; private _fwd = vectorDir _o; private _up = vectorUp _o;
if (isNil "earthworks_anchorGroup" || {isNull earthworks_anchorGroup}) then {
    earthworks_anchorGroup = createGroup [sideLogic, false];
    earthworks_anchorGroup setVariable ["acex_headless_blacklist", true, true];     // ACE must not hand them to a headless client
};
private _anchor = earthworks_anchorGroup createUnit ["Logic", ASLToAGL _wp, [], 0, "CAN_COLLIDE"];
_anchor setPosASL _wp;
_o attachTo [_anchor, _anchor worldToModel ASLToAGL _wp];
_o setVectorDirAndUp [_anchor vectorWorldToModel _fwd, _anchor vectorWorldToModel _up];
_o setVariable ["earthworks_anchor", _anchor];
_o addEventHandler ["Deleted", { deleteVehicle ((_this#0) getVariable ["earthworks_anchor", objNull]) }];