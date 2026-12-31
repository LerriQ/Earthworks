/*
 * earthworks_fnc_groundLost  (client, every frame, from groundRun) - brings back pictures that the game has thrown away
 * As soon as any display that is shown as a texture is closed, also one of another mod (a tablet, the screen of a vehicle), the
 * game drops the content of all of them and puts empty displays with the same names in their place: the ground at every trench
 * would be black for good. Empty ones do not have our mark, so they are noticed at once and painted again, the near ones first.
 */
private _now = diag_tickTime;
if (earthworks_groundLostAt < 0) then {
    // one of them in every frame is enough: they all go together
    if (earthworks_groundWatch isEqualTo []) exitWith {};
    earthworks_groundWatchNo = (earthworks_groundWatchNo + 1) mod count earthworks_groundWatch;
    private _e = earthworks_groundAll get (earthworks_groundWatch#earthworks_groundWatchNo);
    if (!isNil "_e" && {_e#2} && {isNil { (findDisplay (_e#0)) getVariable "earthworks_painted" }}) then { earthworks_groundLostAt = _now + 0.03 };     // the game needs a frame for the new ones
} else {
    if (_now < earthworks_groundLostAt) exitWith {};
    earthworks_groundLostAt = -1;
    private _c = positionCameraToWorld [0, 0, 0];
    {
        if (_y#2 && {isNil { (findDisplay (_y#0)) getVariable "earthworks_painted" }}) then { _y set [2, false]; earthworks_groundLostKeys pushBack [_c distance2D [_y#3, _y#4], _x] };
    } forEach earthworks_groundAll;
    earthworks_groundLostKeys sort false;
};

private _stop = _now + 0.006;
while { earthworks_groundLostKeys isNotEqualTo [] && {diag_tickTime < _stop} } do {
    private _key = (earthworks_groundLostKeys deleteAt (count earthworks_groundLostKeys - 1))#1;
    private _e = earthworks_groundAll get _key;
    if (isNil "_e" || {_e#2}) then { continue };
    private _d = findDisplay (_e#0);
    if (isNull _d) then {
        // nobody looks at it at the moment: the plain ground texture until it is painted in the usual way
        { _x params ["_o"]; if (!isNull _o) then { (getPosWorld _o) params ["_px", "_py"]; _o setObjectMaterial [0, "z\earthworks\addons\trenches\data\ground.rvmat"]; _o setObjectTexture [0, surfaceTexture [_px, _py]]; if (earthworks_heatOn) then { earthworks_heatTodo pushBack _o } } } forEach (_e#1);
        earthworks_groundTodo pushBack [0, _key]; earthworks_groundSort = true;
    } else {
        { ctrlDelete _x } forEach allControls _d;
        [_d, _e#3, _e#4, _e#5, _e#6] call earthworks_fnc_groundPaint;
        _d setVariable ["earthworks_painted", true];
        displayUpdate _d;
        _e set [2, true];
    };
};
