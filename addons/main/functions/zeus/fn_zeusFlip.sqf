/* earthworks_fnc_zeusFlip  (where the Zeus is) - switches Quick Move for the right click menu; the window uses the same choice */
private _last = missionNamespace getVariable ["earthworks_zeusLast", [0, 5, false, 100, 1]];
earthworks_zeusLast = [_last#0, _last#1, !(_last#2), _last#3, _last param [4, 1]];
[["Quick Move is off: soldiers walk to the trench", "Quick Move is on: soldiers stand in the trench at once"] select (earthworks_zeusLast#2)] call earthworks_fnc_zeusSay;