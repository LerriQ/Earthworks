/*
 * earthworks_fnc_groundPiece - the banks of a trench model get a picture of their own (event "init" of earthworks_trench_base on
 * every machine, in the editor also after every move). It waits a moment until the model is where it belongs.
 */
params ["_o"];
if (!isNil "earthworks_heatModels") then { earthworks_heatModels = earthworks_heatModels - [objNull]; earthworks_heatModels pushBackUnique _o };        // see earthworks_fnc_heat
if (!hasInterface || {isNil "earthworks_groundNew"} || {!earthworks_set_ground}) exitWith {};
earthworks_groundNew pushBack [_o, diag_tickTime + 0.3];
