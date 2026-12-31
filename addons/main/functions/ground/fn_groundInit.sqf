/*
 * earthworks_fnc_groundInit  (called from preInit and by the editor, every machine with a screen)
 * Ground tiles and banks look like the ground around them: the satellite map of the terrain mixed with the ground
 * textures that lie there. Both are drawn as pictures into a display, which the tiles show as their texture
 * (one per 4 x 4 tiles of a size, one per trench model). Only looks: nothing of it exists on a dedicated server.
 */
if (!hasInterface) exitWith {};
{ (findDisplay _x) closeDisplay 1 } forEach (uiNamespace getVariable ["earthworks_groundOpen", []]);     // of the mission before
uiNamespace setVariable ["earthworks_groundOpen", []];
earthworks_groundAll = createHashMap;    // key -> [display, [[object, material], ...], painted?, centre x, centre y, size, heading, pixels]
earthworks_groundTodo = [];              // [distance, key] waiting to be painted
earthworks_groundNew = [];               // models that were just created: [object, time]
earthworks_heatOn = false;               // somebody looks through a thermal sight, see earthworks_fnc_heat
earthworks_heatNext = 0;
earthworks_heatModels = [];              // all trench models
earthworks_heatWas = [];                 // [object, selection, texture it had]
earthworks_heatTodo = [];                // objects that just got a new texture
earthworks_heatKeys = [];                // cells still to be looked at
earthworks_groundBusy = [];              // [key, helper object, next time, step, display]
if (isNil "earthworks_groundShare") then { earthworks_groundShare = 0.35 };            // how much of the satellite map: near by the terrain shows only the ground textures, from 60 m only the map
earthworks_groundPool = createHashMap;   // pixels -> displays that can be used again
earthworks_groundOn = earthworks_set_ground;
earthworks_groundNext = 0;
earthworks_groundWatch = [];             // keys of all painted pictures, see groundLost
earthworks_groundWatchNo = 0;
earthworks_groundLostAt = -1;            // some have been thrown away: when to look for all of them
earthworks_groundLostKeys = [];          // [distance, key] to be painted again, the nearest last
earthworks_groundRound = [];             // painted pictures near the camera that are drawn once more, the nearest last
earthworks_groundFresh = 0;              // when the next one is due
earthworks_groundPause = 0;              // nothing is drawn at the moment: next try
earthworks_groundSort = false;
if (isNil "earthworks_groundGrain") then { earthworks_groundGrain = 0.5 };            // structure of the ground texture, the rest is its average colour (the game draws it small without smoothing)
earthworks_groundTones = createHashMap;  // ground texture -> average colour
[0, 0] call earthworks_fnc_groundMap;      // reads the terrain's materials now, while the game is loading anyway
