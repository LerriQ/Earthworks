/*
 * earthworks_fnc_saveWatch  (server, all the time in an Antistasi campaign) - see earthworks_fnc_saveInit
 * 0: until somebody has chosen a campaign    1: until it runs    2: has Antistasi saved?
 */
switch (earthworks_saveStep) do {
    case 0: {
        if (isNil "A3A_saveData" || {!(A3A_saveData isEqualType createHashMap)}) exitWith {};
        earthworks_saveStep = 1;
        // Antistasi loads in a moment. A copied campaign takes over the buildings of the old one
        if (!earthworks_set_antistasi || {(A3A_saveData getOrDefault ["startType", "new"]) == "new"}) exitWith {};
        private _data = [A3A_saveData getOrDefault ["gameID", ""], A3A_saveData getOrDefault ["serverID", false]] call earthworks_fnc_saveOwn;
        if (_data isNotEqualTo []) then { [_data] call earthworks_fnc_saveUnpack };
    };
    case 1: {
        if ((missionNamespace getVariable ["A3A_startupState", ""]) != "completed") exitWith {};
        earthworks_saveStep = 2;
        earthworks_saveSeen = call earthworks_fnc_saveTime;
        [{ call earthworks_fnc_saveGuns }, [], 5] call CBA_fnc_waitAndExecute;       // Antistasi is busy with them for a moment
        // once a second is enough from now on
        [earthworks_saveRun] call CBA_fnc_removePerFrameHandler;
        earthworks_saveRun = [{ call earthworks_fnc_saveWatch }, 1] call CBA_fnc_addPerFrameHandler;
    };
    case 2: {
        if (earthworks_saveAsked) exitWith { [earthworks_saveRun] call CBA_fnc_removePerFrameHandler };
        private _now = call earthworks_fnc_saveTime;
        if (_now == earthworks_saveSeen) exitWith {};
        earthworks_saveSeen = _now;
        [A3A_saveTarget#1, A3A_saveTarget#0, if (earthworks_set_antistasi) then { call earthworks_fnc_savePack } else { [] }] call earthworks_fnc_saveOwn;
    };
};
