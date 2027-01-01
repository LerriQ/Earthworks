/* earthworks_fnc_postInit */
[{ call earthworks_fnc_aiTrench }, 0.1] call CBA_fnc_addPerFrameHandler;
[{ call earthworks_fnc_aiRepair }, 5] call CBA_fnc_addPerFrameHandler;
call earthworks_fnc_blastInit;
if (!isServer) then { ["earthworks_srvLists", [clientOwner]] call CBA_fnc_serverEvent };
if (isServer) then {
    if (!isNil "earthworks_fnc_oldVars") then { call earthworks_fnc_oldVars };
    call earthworks_fnc_preStart;
    [{ call earthworks_fnc_srvLoop }, 5] call CBA_fnc_addPerFrameHandler;
};
// A savegame brings back variables, objects, handlers and the dug terrain, but no displays, and
// diag_tickTime starts again with every start of the game
addMissionEventHandler ["Loaded", {
    earthworks_dummyScan = 0;
    { missionNamespace setVariable [_x, 0] } forEach ["earthworks_nearT", "earthworks_plantNext", "earthworks_groundFresh", "earthworks_groundPause", "earthworks_heatNext"];
    { _x set [3, -1] } forEach earthworks_dummies;
    { deleteVehicle (_x#1) } forEach earthworks_shovels;     // the next stroke brings them back
    earthworks_shovels = [];
    if (!isNil "earthworks_groundAll") then {        // the pictures are gone
        earthworks_groundBusy = []; earthworks_groundNext = 0; earthworks_groundTodo = [];
        { _y set [2, false]; earthworks_groundTodo pushBack [0, _x] } forEach earthworks_groundAll;
    };
    if (earthworks_placing) then { call earthworks_fnc_placeEnd };
    if (isServer) then {
        // finish what was still queued, and make sure that every trench is as deep as it should be
        earthworks_coverBusy = false;
        [[], keys earthworks_verts] call earthworks_fnc_updateCover;
    };
}];
if (!hasInterface) exitWith {};
if (isClass (configFile >> "CfgDigIn")) then {        // its name before version 3.3
    diag_log text "[Earthworks] the old mod Dig In is loaded as well";
    [{ !isNull player }, { hint "Earthworks\n\nThe old version of this mod, Dig In, is loaded as well. Please switch one of them off, or everything is there twice." }] call CBA_fnc_waitUntilAndExecute;
};
[{ !isNull player }, {
    [player] call earthworks_fnc_addActions;
    if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then { call earthworks_fnc_aceInit };
    player addEventHandler ["Respawn", { [_this#0] call earthworks_fnc_addActions }];
    ["unit", { params ["_new"]; [_new] call earthworks_fnc_addActions }] call CBA_fnc_addPlayerEventHandler;
    [{ call earthworks_fnc_siteVisuals }, 0.05] call CBA_fnc_addPerFrameHandler;
    [{ call earthworks_fnc_groundRun }, 0] call CBA_fnc_addPerFrameHandler;
    [{ call earthworks_fnc_heat }, 0] call CBA_fnc_addPerFrameHandler;
    earthworks_fallenZ = 0;
    [{ call earthworks_fnc_fallen }, 0] call CBA_fnc_addPerFrameHandler;
    [{ call earthworks_fnc_scan }, 0.25] call CBA_fnc_addPerFrameHandler;
    [{ call earthworks_fnc_updateMarkers }, 3] call CBA_fnc_addPerFrameHandler;
    [{ call earthworks_fnc_hideLights }, 1] call CBA_fnc_addPerFrameHandler;
    addMissionEventHandler ["Draw3D", { call earthworks_fnc_draw3D }];
}] call CBA_fnc_waitUntilAndExecute;
