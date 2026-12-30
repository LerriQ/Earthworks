/*
 * earthworks_fnc_edenInit  (editor only, whenever a scenario is opened, started anew or a preview has ended)
 * In the editor the trenches are dug for real, so that the mission maker sees what he gets and can place
 * people in them. CBA's timers do not run there: earthworks_fnc_edenFrame does everything.
 * The engine puts the ground back for a preview; should it ever forget to, the heights are kept here.
 */
(uiNamespace getVariable ["earthworks_edenGround", ["", createHashMap]]) params ["_world", "_heights"];
if (_world == worldName) then {
    private _c = earthworks_cellSize; private _list = [];
    { private _p = [(_x#0) * _c, (_x#1) * _c]; if (abs (getTerrainHeight _p - _y) > 0.005) then { _list pushBack [_p#0, _p#1, _y] } } forEach _heights;
    if (_list isNotEqualTo []) then { setTerrainHeight [_list, false] };
};
uiNamespace setVariable ["earthworks_edenGround", [worldName, earthworks_base]];
{ removeMissionEventHandler _x } forEach (missionNamespace getVariable ["earthworks_edenEH", []]);
earthworks_edenEH = [["EachFrame", addMissionEventHandler ["EachFrame", { call earthworks_fnc_edenFrame }]], ["Draw3D", addMissionEventHandler ["Draw3D", { call earthworks_fnc_edenDraw }]]];
call earthworks_fnc_groundInit;
if (!isNil "earthworks_fnc_oldEden") then { call earthworks_fnc_oldEden };       // missions made with Dig In
earthworks_edenDirty = true;             // something changed, set by the events in the config of earthworks_eden
earthworks_edenUndo = "";                // came from "Undo", "Redo" or opening a file (""): take everything as it is, do not snap. false = a change by hand
earthworks_edenMoving = [];              // [section that is being moved, what it would snap to, lines]
earthworks_edenNext = 0;