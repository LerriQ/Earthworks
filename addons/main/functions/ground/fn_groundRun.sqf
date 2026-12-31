/*
 * earthworks_fnc_groundRun  (client, every frame) - paints what is waiting, a few thousandths of a second per frame
 */
private _now = diag_tickTime;
if (earthworks_groundNew isNotEqualTo [] && {_now > earthworks_groundNew#0#1}) then {
    private _due = earthworks_groundNew select { _now > _x#1 }; earthworks_groundNew = earthworks_groundNew select { _now <= _x#1 };
    {
        private _o = _x#0;
        // (green previews and red ones in the editor keep their colour, most models have earth only)
        if (isNull _o || {((getObjectTextures _o) param [0, "#"]) select [0, 5] == "#(arg"} || {!("camo" in selectionNames _o)}) then { continue };
        (0 boundingBoxReal _o) params ["_lo", "_hi"];
        private _r = 2 * ((abs (_lo#0)) max (abs (_lo#1)) max (_hi#0) max (_hi#1));
        private _w = [8, 12, 16, 24, 32] param [[8, 12, 16, 24, 32] findIf { _x >= _r }, 32];
        (getPosWorld _o) params ["_px", "_py"];
        private _id = _o getVariable "earthworks_groundId";
        if (isNil "_id") then { _id = 1 + (missionNamespace getVariable ["earthworks_groundIds", 0]); earthworks_groundIds = _id; _o setVariable ["earthworks_groundId", _id] };
        private _key = ["p", _id];
        private _old = earthworks_groundAll get _key;
        if (!isNil "_old") then { [_old#0, _old#7] call earthworks_fnc_groundFree };
        earthworks_groundAll set [_key, ["", [[_o, format ["z\earthworks\addons\trenches\data\ground\p%1_%2.rvmat", _w, earthworks_groundLight]]], false, _px, _py, _w, getDir _o, [256, 512] select (_w > 8)]];
        earthworks_groundTodo pushBack [0, _key]; earthworks_groundSort = true;
    } forEach _due;
};

call earthworks_fnc_groundLost;

private _stop = _now + 0.003;
{
    _x params ["_key", "_help", "_at", "_step", "_was"];
    private _e = earthworks_groundAll get _key;
    // filled in, or dug again in the meantime
    if (isNil "_e" || {_e#0 != _was}) then { deleteVehicle _help; _x set [3, 9]; continue };
    if (_step == 0) then {
        // the game makes the display when something with this texture is drawn for the first time, two frames later
        private _d = findDisplay (_e#0);
        if (isNull _d) then {
            if (_now > _at) then {
                // nothing was drawn (map open, loading): this name never gets a display any more, the next try needs a new one
                deleteVehicle _help; [_e#0, 0, true] call earthworks_fnc_groundFree; _e set [0, ""]; _e set [8, (_e param [8, 0]) + 1]; _x set [3, 9]; earthworks_groundTodo pushBack [0, _key]; earthworks_groundSort = true;
                earthworks_groundPause = _now + 2 };
            continue;
        };
        if (diag_tickTime > _stop) then { continue };
        { ctrlDelete _x } forEach allControls _d;
        [_d, _e#3, _e#4, _e#5, _e#6] call earthworks_fnc_groundPaint;
        _d setVariable ["earthworks_painted", true];
        displayUpdate _d;
        _x set [2, _now + 0.12]; _x set [3, 1];
        continue;
    };
    if (_now < _at) then { continue };
    displayUpdate findDisplay (_e#0);       // the pictures may still have been loading
    private _name = [_e] call earthworks_fnc_groundName;
    if (_step == 1) then {
        _e set [2, true];
        { _x params ["_o", "_mat"]; if (!isNull _o) then { _o setObjectMaterial [0, _mat]; _o setObjectTexture [0, _name]; if (earthworks_heatOn) then { earthworks_heatTodo pushBack _o } } } forEach (_e#1);
    } else {
        deleteVehicle _help;
        // a model from the server: its first texture may have arrived after ours
        if (_key#0 isEqualTo "p") then { { _x params ["_o"]; if (((getObjectTextures _o) param [0, "#"]) select [0, 1] != "#") then { _o setObjectTexture [0, _name] } } forEach (_e#1) };
    };
    _x set [2, _now + ([0.3, 1.5, 6, 0] select ((_step - 1) min 3))]; _x set [3, _step + 1];
} forEach earthworks_groundBusy;
earthworks_groundBusy = earthworks_groundBusy select { _x#3 < 5 };

if (_now > earthworks_groundNext) then {
    earthworks_groundNext = _now + 2; earthworks_groundSort = true;
    // nobody shows them any more
    private _gone = [];
    {
        _y set [1, (_y#1) select { !isNull (_x#0) }];
        if ((_y#1) isEqualTo []) then { _gone pushBack [_x, _y#0, _y#7] };
    } forEach earthworks_groundAll;
    { [_x#1, _x#2] call earthworks_fnc_groundFree; earthworks_groundAll deleteAt (_x#0) } forEach _gone;
    earthworks_groundWatch = (keys earthworks_groundAll) select { (earthworks_groundAll get _x)#2 };
};

// What is painted stays right: a ground texture that was still loading (slow disk, just joined) would otherwise stay plain for
// good. One picture after the other is drawn again, the near ones first.
if (_now > earthworks_groundFresh && {!visibleMap}) then {
    earthworks_groundFresh = _now + 0.25;
    if (earthworks_groundRound isEqualTo []) then {
        private _c = positionCameraToWorld [0, 0, 0];
        { if (_y#2) then { private _far = _c distance2D [_y#3, _y#4]; if (_far < 120) then { earthworks_groundRound pushBack [_far, _x] } } } forEach earthworks_groundAll;
        earthworks_groundRound sort false;
        earthworks_groundFresh = _now + ([3, 10] select (earthworks_groundRound isEqualTo []));
    } else {
        private _e = earthworks_groundAll get ((earthworks_groundRound deleteAt (count earthworks_groundRound - 1))#1);
        if (!isNil "_e" && {_e#2}) then { displayUpdate findDisplay (_e#0) };
    };
};

if (earthworks_groundTodo isEqualTo [] || {_now < earthworks_groundPause} || {visibleMap}) exitWith {};
private _wait = { _x#3 == 0 && {!isNull (_x#1)} } count earthworks_groundBusy;
if (_wait >= 12 || {count earthworks_groundAll - count earthworks_groundTodo >= 300}) exitWith {};     // (more keep the plain texture: memory, and every painted tile is drawn on its own)
private _c = positionCameraToWorld [0, 0, 0];
if (earthworks_groundSort) then {
    earthworks_groundSort = false;
    earthworks_groundTodo = earthworks_groundTodo select { (_x#1) in earthworks_groundAll };
    { private _e = earthworks_groundAll get (_x#1); _x set [0, _c distance2D [_e#3, _e#4]] } forEach earthworks_groundTodo;
    earthworks_groundTodo sort false;
};
// a helper in the ground in front of the camera shows a picture first, the tiles follow when it has been drawn
private _p = screenToWorld [0.5, 0.5];
if (_p distance _c > 60) then { _p = _c getPos [25, _c getDir positionCameraToWorld [0, 0, 1]] };
_p set [2, (getTerrainHeightASL _p) - 0.5];
private _seen = worldToScreen ASLToAGL _p;
if (_seen isEqualTo [] || {_seen#0 < 0} || {_seen#0 > 1} || {_seen#1 < safeZoneY} || {_seen#1 > safeZoneY + safeZoneH}) exitWith {};
while { earthworks_groundTodo isNotEqualTo [] && {_wait < 12} } do {
    (earthworks_groundTodo select -1) params ["_dist", "_key"];
    if (_dist > 250) exitWith {};
    earthworks_groundTodo deleteAt (count earthworks_groundTodo - 1);
    private _e = earthworks_groundAll get _key;
    if (isNil "_e") then { continue };
    private _pool = earthworks_groundPool getOrDefault [_e#7, []];
    if (_e#0 == "" && {_pool isNotEqualTo []}) then { _e set [0, _pool deleteAt (count _pool - 1)] };
    if (_e#0 == "") then {
        private _no = 1 + (uiNamespace getVariable ["earthworks_groundNo", 0]); uiNamespace setVariable ["earthworks_groundNo", _no];      // a name is never used twice
        _e set [0, format ["earthworks_ground%1", _no]];
        (uiNamespace getVariable "earthworks_groundOpen") pushBack (_e#0);
    };
    private _name = [_e] call earthworks_fnc_groundName;
    if (_e param [8, 0] >= 3) then {
        // the helper was not drawn three times: the tiles show the picture themselves as soon as somebody looks at them
        { _x params ["_o", "_mat"]; if (!isNull _o) then { _o setObjectMaterial [0, _mat]; _o setObjectTexture [0, _name]; if (earthworks_heatOn) then { earthworks_heatTodo pushBack _o } } } forEach (_e#1);
        earthworks_groundBusy pushBack [_key, objNull, 1e10, 0, _e#0];
    } else {
        private _help = createSimpleObject ["earthworks_tile_s5", _p, true];
        _help setObjectTexture [0, _name];
        earthworks_groundBusy pushBack [_key, _help, _now + 1, 0, _e#0];
        _wait = _wait + 1;
    };
};
