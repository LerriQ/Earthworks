/*
 * earthworks_fnc_aiRepair  (every machine, every 5 s)
 * Soldiers who came from another machine half way through something (their player left, somebody else took
 * command, headless client) get back what earthworks_fnc_aiWork or earthworks_fnc_aiTrench had switched off there.
 */
{
    if (_x getVariable ["earthworks_aiWorker", false] && {isNil { _x getVariable "earthworks_aiWorkRun" }}) then {
        [_x, false] call earthworks_fnc_workAnim;
        _x call earthworks_fnc_aiWorkEnd;
    };
    if (_x getVariable ["earthworks_aiHold", false] && {!(_x in earthworks_aiHeld)} && {count earthworks_cells == 0 || {!(_x in earthworks_aiNear)}}) then {
        _x call earthworks_fnc_aiRelease;
    };
} forEach (allUnits select { local _x });
