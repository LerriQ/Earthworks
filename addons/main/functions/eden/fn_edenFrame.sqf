/* earthworks_fnc_edenFrame  (editor, every frame) - waits until the mouse is let go, then brings the trenches up to date */
if (!is3DEN) exitWith {};
call earthworks_fnc_grassUpdate;
call earthworks_fnc_groundRun;
earthworks_daylight = (getLighting#1) > 200;
if (diag_tickTime < earthworks_edenNext) exitWith {};
if (current3DENOperation != "") exitWith {
    earthworks_edenNext = diag_tickTime + 0.04;
    private _sel = (get3DENSelected "object") select { _x isKindOf "earthworks_eden_base" };
    if (count _sel != 1) exitWith { earthworks_edenMoving = [] };
    private _ent = _sel#0;
    (getPosWorld _ent) params ["_x0", "_y0"]; private _dir = getDir _ent;
    private _was = _ent getVariable ["earthworks_edenAt", []];
    if (_was isNotEqualTo [] && {[_x0, _y0] distance2D _was < 0.05} && {abs (((_dir - (_was#2) + 1260) mod 360) - 180) < 0.5}) exitWith {};
    earthworks_edenDirty = true;
    // take it out of the trench, so that its old place counts as free
    private _i = earthworks_preHave findIf { (_x#0) isEqualTo _ent && {!isNull (_x#2)} };
    if (_i >= 0) then {
        earthworks_batch = [];
        [(earthworks_preHave#_i)#2] call earthworks_fnc_srvRemove;
        (earthworks_preHave#_i) set [2, objNull];
        call earthworks_fnc_batchEnd;
    };
    private _s = [_ent, _was] call earthworks_fnc_edenSnap;
    private _lines = [];
    if (_s isNotEqualTo []) then {
        _s params ["", "", "", "_pose"];
        _lines = [earthworks_defs get getText (configOf _ent >> "earthworks_def"), _pose#0, _pose#1, _pose#2, sideUnknown] call earthworks_fnc_outline;
    };
    earthworks_edenMoving = [_ent, _s, _lines];
};
earthworks_edenMoving = [];
if (!earthworks_edenDirty) exitWith {};
earthworks_edenDirty = false;
call earthworks_fnc_edenSync;
call earthworks_fnc_edenUp;
earthworks_edenDirty = false;            // (its own changes)
earthworks_edenNext = diag_tickTime + 0.05;