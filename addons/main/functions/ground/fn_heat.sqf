/*
 * earthworks_fnc_heat  (client, every frame) - dug ground looks like the ground around it in thermal sights
 * The game works out the heat of an object in daylight from the brightness of its texture alone: white is 2 degrees colder than the
 * air, black 5 degrees warmer (neither the heat values of a class nor those of a material change that). The terrain is about as cool
 * as a surface with the brightness 0.84, early in the morning 0.76 to 0.8 (measured from 7 to 18 h on Stratis, Altis, Livonia, Hebontes
 * and Dogechnya). So the ground tiles and trenches have that colour as long as somebody looks through a thermal sight, where nobody can see it.
 * currentVisionMode tells what the present view shows, not what a sight is set to that nobody looks through.
 */
private _unit = call CBA_fnc_currentUnit;
private _on = currentVisionMode _unit == 2;
// a drone, also when it is controlled from a terminal
if (!_on && {cameraOn != _unit} && {unitIsUAV cameraOn}) then { _on = (crew cameraOn) findIf { currentVisionMode _x == 2 } >= 0 };
// the camera of Zeus (also with Zeus Enhanced) and the spectator of ACE
if (!_on && {!isNull curatorCamera}) then {
    private _zeus = getAssignedCuratorLogic player;
    _on = ((_zeus getVariable ["bis_fnc_curatorVisionModes_modes", [-1, -2]]) param [_zeus getVariable ["bis_fnc_curatorVisionModes_current", 0], -1]) >= 0;
};
if (!_on && {!isNull (missionNamespace getVariable ["ace_spectator_camera", objNull])}) then { _on = (missionNamespace getVariable ["ace_spectator_camVision", -2]) >= 0 };
if (!_on && {!earthworks_heatOn}) exitWith {};

if (!_on) exitWith {
    earthworks_heatOn = false;
    { _x params ["_o", "_i", "_was"]; if (!isNull _o) then { _o setObjectTexture [_i, _was] } } forEach earthworks_heatWas;
    earthworks_heatWas = []; earthworks_heatTodo = []; earthworks_heatKeys = [];
};
if (!earthworks_heatOn) then {
    private _sun = -((getLighting#2)#2);
    earthworks_heatCool = format ["#(argb,8,8,3)color(%1,%1,%1,1,co)", (0.845 - ([0, 0.18] select (dayTime < 12)) * (0 max (0.9 - _sun) min 0.5)) toFixed 3];
};
private _cool = earthworks_heatCool;
private _look = {
    if (isNull _this) exitWith {};
    private _o = _this;
    // (previews are green or red: a plain colour in the first place)
    { if (toLowerANSI _x != _cool && {_forEachIndex < 2} && {_forEachIndex > 0 || {_x select [0, 6] != "#(argb"}}) then { earthworks_heatWas pushBack [_o, _forEachIndex, _x]; _o setObjectTexture [_forEachIndex, _cool] } } forEach getObjectTextures _o;
};
private _now = diag_tickTime;
// everything at once in the first moment, after that a bit in every frame: something was dug in the meantime
private _stop = _now + ([1e6, 0.0005] select earthworks_heatOn);
if (!earthworks_heatOn || {earthworks_heatKeys isEqualTo [] && {_now > earthworks_heatNext}}) then {
    earthworks_heatKeys = keys earthworks_cells;
    earthworks_heatModels = earthworks_heatModels - [objNull];
    // (a new model first waits for its picture, see groundRun)
    earthworks_heatTodo append (earthworks_heatModels - (earthworks_groundNew apply { _x#0 }));
    earthworks_heatOn = true;
};
// what just got its picture comes first
{ _x call _look } forEach earthworks_heatTodo;
earthworks_heatTodo = [];
while { earthworks_heatKeys isNotEqualTo [] && {diag_tickTime < _stop} } do {
    { _y call _look } forEach ((earthworks_cells getOrDefault [earthworks_heatKeys deleteAt (count earthworks_heatKeys - 1), [[], createHashMap]])#1);
    earthworks_heatNext = _now + 2;
};
