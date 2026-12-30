/*
 * earthworks_fnc_oldVars  (server, right before earthworks_fnc_preStart)
 * What the mission maker set in the editor is written into the mission together with the name of the variable.
 * Missions made with Dig In have the old ones there.
 */
private _all = allMissionObjects "earthworks_eden_base" + allMissionObjects "earthworks_deploy_point";
if (_all isEqualTo []) exitWith {};
{
    private _obj = _x;
    {
        private _value = _obj getVariable ("digin_" + _x);
        if (!isNil "_value") then { _obj setVariable ["earthworks_" + _x, _value, true] };
    } forEach ["order", "deploySide", "deployName", "upNet", "upR", "upL", "noPost"];
} forEach (_all + allUnits);
