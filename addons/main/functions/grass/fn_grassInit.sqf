/*
 * earthworks_fnc_grassInit  (called from preInit, every machine with a screen)
 * No grass around trenches. The terrain's clutter is cut by invisible local cutters on one
 * world-aligned grid, so neighbouring trenches share them. Input: the dug cells (earthworks_cells).
 */
if (!hasInterface) exitWith {};
earthworks_grassDirty = false;           // the dug cells changed
earthworks_grassRadius = -1;             // radius the cutters were laid out for
earthworks_grassBlocks = createHashMap;  // 8 m block with dug ground -> grid points it wants clear
earthworks_grassUse = createHashMap;     // grid point -> number of blocks that want it
earthworks_grassCutters = createHashMap; // grid point -> cutter
earthworks_grassTodo = [];               // [block, add?]
earthworks_grassMake = [];               // grid points waiting for a cutter
earthworks_grassKill = [];               // grid points whose cutter is no longer wanted
earthworks_grassTouch = createHashMap;   // terrain vertices to touch, so that grass grows back
// added after the handler that fills earthworks_cells, so this runs when the cells are up to date
["earthworks_cell", { earthworks_grassDirty = true }] call CBA_fnc_addEventHandler;
[{ call earthworks_fnc_grassUpdate }, 0] call CBA_fnc_addPerFrameHandler;
// the map's own plants on our ground, see earthworks_fnc_grassPlant
earthworks_plants = createHashMap;       // tile -> [plants, tile object]
earthworks_plantNo = 0;
earthworks_plantOver = [];               // bridges and banks of earth nearby: nothing grows through them
earthworks_plantMuch = -1;
earthworks_plantRound = [];              // [distance, cell] still to be looked at, the nearest last
earthworks_plantNext = 0;
earthworks_plantKinds = createHashMap;   // surface -> plants
// maps with the light of Livonia draw their grass much darker than objects with the same model
earthworks_plantOdd = [0, 1] select (getNumber (configFile >> "CfgWorlds" >> worldName >> "HDRNewPars" >> "eyeAdaptFactorDark") < 0.5);
earthworks_plantPer = getNumber (configFile >> "CfgWorlds" >> worldName >> "clutterGrid"); // plants per square metre
earthworks_plantPer = if (earthworks_plantPer > 0) then { 1.5 min (1 / earthworks_plantPer ^ 2) } else { 1 };
[{ call earthworks_fnc_grassPlant }, 0] call CBA_fnc_addPerFrameHandler;
