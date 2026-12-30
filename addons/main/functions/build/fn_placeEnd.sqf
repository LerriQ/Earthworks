/* earthworks_fnc_placeEnd  (client) - leaves placement mode */
if (!earthworks_placing) exitWith {};
earthworks_placing = false;
[earthworks_pl get "pfh"] call CBA_fnc_removePerFrameHandler;
{ deleteVehicle (_x#0) } forEach (earthworks_pl get "ghosts");
{ (findDisplay 46) displayRemoveEventHandler _x } forEach (earthworks_pl get "eh");
{ inGameUISetEventHandler [_x, ""] } forEach ["PrevAction", "NextAction", "Action"];
(earthworks_pl get "unit") removeAction (earthworks_pl get "fire");
"earthworks_help" cutText ["", "PLAIN"];
