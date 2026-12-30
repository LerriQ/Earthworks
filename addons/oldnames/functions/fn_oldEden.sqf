/*
 * earthworks_fnc_oldEden  (editor only, when a scenario is opened)
 * Gives everything from Dig In its new class and takes its settings along. After saving, the mission has no old names any more.
 * The editor makes a new object with a new number for that, one frame later: it is found again by its place.
 */
private _old = (all3DENEntities#0) select { ((typeOf _x) select [0, 6]) == "digin_" };
private _free = (all3DENEntities#0) select { ((_x get3DENAttribute "digin_holdPost") param [0]) isEqualTo false };     // soldiers who do not hold their trench
if (_old isEqualTo [] && {_free isEqualTo []}) exitWith {};
{ _x set3DENAttribute ["earthworks_holdPost", false]; _x set3DENAttribute ["digin_holdPost", true] } forEach _free;
private _todo = _old apply {
    private _obj = _x;
    ["earthworks_" + ((typeOf _obj) select [6]), (_obj get3DENAttribute "position")#0,
        (["deploySide", "signSide", "signName", "upNet", "upR", "upL"] apply { [_x, (_obj get3DENAttribute ("digin_" + _x)) param [0]] }) select { !isNil { _x#1 } }]
};
{ [_x] set3DENObjectType ((_todo#_forEachIndex)#0) } forEach _old;
_todo spawn {
    private _end = diag_tickTime + 10;
    waitUntil { uiSleep 0.1; (all3DENEntities#0) findIf { ((typeOf _x) select [0, 6]) == "digin_" } < 0 || {diag_tickTime > _end} };
    private _all = all3DENEntities#0; private _lost = 0;
    {
        _x params ["_class", "_pos", "_set"];
        // (earthworks_fnc_edenSync may have put it right on its node or on the slope in the meantime)
        private _near = (_all select { typeOf _x == _class }) apply { [((_x get3DENAttribute "position")#0) distance2D _pos, _all find _x] };
        _near sort true;
        if ((_near param [0, [9]])#0 > 1) then { _lost = _lost + 1; continue };
        private _obj = _all deleteAt (_near#0#1);
        { _obj set3DENAttribute ["earthworks_" + (_x#0), _x#1] } forEach _set;
    } forEach _this;
    diag_log text format ["[Earthworks] mission made with Dig In: %1 parts renamed, %2 not found again", count _this - _lost, _lost];
    if (_this isNotEqualTo []) then { [format ["Earthworks: %1 parts of this scenario still had the old name Dig In and were renamed. Save the scenario to keep that.", count _this], 0, 12] call BIS_fnc_3DENNotification };
};
