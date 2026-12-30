/*
 * earthworks_fnc_aiOrder  (client, squad leader) - AI members build everything unfinished nearby
 * Params: [start?]
 */
params ["_start"];
earthworks_aiRun = earthworks_aiRun + 1;      // workers of an older order stop by themselves
if (!_start) exitWith {
    earthworks_aiBusy = false;
    ["Squad stops building"] call earthworks_fnc_notify;
};
private _workers = (units player) select { !isPlayer _x && {alive _x} && {vehicle _x == _x} && {local _x} && {[_x] call earthworks_fnc_hasTool} };
if (_workers isEqualTo []) exitWith { ["No AI squad members available", true] call earthworks_fnc_notify };
earthworks_aiBusy = true;
[format ["%1 squad members start building", count _workers]] call earthworks_fnc_notify;
private _threads = _workers apply { [_x, earthworks_aiRun] spawn earthworks_fnc_aiWork };
[_threads, earthworks_aiRun] spawn {
    params ["_threads", "_run"];
    waitUntil { sleep 1; !earthworks_aiBusy || {_run != earthworks_aiRun} || {_threads findIf { !scriptDone _x } < 0} };
    if (_run == earthworks_aiRun) then { earthworks_aiBusy = false };
};
