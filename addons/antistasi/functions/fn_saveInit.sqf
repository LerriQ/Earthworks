/*
 * earthworks_fnc_saveInit  (server, once) - what is built in an Antistasi campaign is saved with it and comes back with it
 * Antistasi only saves what it knows. Two ways to add to it:
 * Antistasi Ultimate asks other mods for their data and gives it back (its events serverGameSave and serverGameLoad), it lies in the
 * campaign then. The community version does not: there we keep a save of our own beside it, see earthworks_fnc_saveOwn.
 * This addon is only loaded together with Antistasi, and any other mission ends here at once: the marker of the headquarters
 * is in every map of both versions.
 */
if !("Synd_HQ" in allMapMarkers) exitWith {};
earthworks_saveAsked = false;        // this Antistasi asks us
earthworks_saveBack = false;         // the buildings of this campaign are back already
earthworks_saveStep = 0;
earthworks_saveSeen = "";
earthworks_saveLater = [];          // guns that are still to come, see earthworks_fnc_saveGuns
["A3A_event_serverGameSave", {
    params ["_all"];
    earthworks_saveAsked = true;
    if (!earthworks_set_antistasi || {!(_all isEqualType createHashMap)}) exitWith {};
    isNil { _all set ["earthworks_buildings", call earthworks_fnc_savePack] };
    [""] call earthworks_fnc_saveOwn;        // from the time before this Antistasi asked us
}] call CBA_fnc_addEventHandler;
["A3A_event_serverGameLoad", {
    params ["_all"];
    if (!earthworks_set_antistasi || {earthworks_saveBack} || {!(_all isEqualType createHashMap)}) exitWith {};
    private _data = _all getOrDefault ["earthworks_buildings", []];
    isNil { [_data] call earthworks_fnc_saveUnpack };       // now, before Antistasi puts vehicles and boxes back: they may stand in a trench
}] call CBA_fnc_addEventHandler;
earthworks_saveRun = [{ call earthworks_fnc_saveWatch }, 0.05] call CBA_fnc_addPerFrameHandler;
