/* earthworks_fnc_saveTime  (server) - when did Antistasi save this campaign last? As text, "" = not yet */
if (isNil "A3A_saveTarget" || {isNil "A3A_fnc_returnSavedStat"}) exitWith { "" };
private _t = ["saveTime"] call A3A_fnc_returnSavedStat;
if (isNil "_t") then { "" } else { str _t }
