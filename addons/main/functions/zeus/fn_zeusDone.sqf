/* earthworks_fnc_zeusDone  (where the Zeus is) - tells him what happens now. Params: [plan, number of soldiers] */
params ["_plan", "_all"];
private _n = count _plan;
[if (_n < _all) then { format ["%1 soldiers man the trench, %2 found no place", _n, _all - _n] } else { format ["%1 soldiers man the trench", _n] }] call earthworks_fnc_zeusSay;