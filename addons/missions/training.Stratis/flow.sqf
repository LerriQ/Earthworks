/* guided tasks: each one is checked against the state of Earthworks */
waitUntil { !isNull player && {time > 0} && {!isNil "earthworks_defs"} };
sleep 2;

private _tasks = [
    ["earthworks_t1", "Dig a trench", "Press Ctrl+B, choose Trenches and then Trench, and left click to place it. Stand next to it and press Alt+B to dig."],
    ["earthworks_t2", "Extend the trench", "Press Ctrl+B, pick a trench piece and aim at a blue marker at the end of your trench so it snaps on. Scroll to change the direction. Left click to place it, then press Alt+B to dig it."],
    ["earthworks_t3", "Build a FOB radio", "Press Ctrl+B, choose Support and then FOB Radio, and left click to place it. Press Alt+B next to it to build it."],
    ["earthworks_t4", "Build cover", "Stay within 300 m of the radio, press Ctrl+B and place a Machine Gun (Emplacements) or a wall (Sandbags). Press Alt+B to build it."],
    ["earthworks_t5", "Let your squad build", "Press Ctrl+B and place one more blueprint. Then open the scroll menu and choose Order squad to build."],
    ["earthworks_t6", "Bring supplies", "Drive the supply truck to within 40 m of the FOB radio. Then open the scroll menu and choose Unload supplies."]
];

// remembered, so things done early still count
private _done = [false, false, false, false, false, false];
private _current = -1;

private _start = {
    params ["_i"];
    (_tasks select _i) params ["_id", "_title", "_text"];
    [player, _id, [_text, _title, ""], objNull, "ASSIGNED", -1, true] call BIS_fnc_taskCreate;
    diag_log format ["[earthworks] training: task %1 assigned", _i + 1];
};

_current = 0;
[_current] call _start;

while { _current < count _tasks } do {
    private _built = (missionNamespace getVariable ["earthworks_sites", []]) select { !isNull _x && {_x getVariable ["earthworks_built", false]} };
    private _trenches = _built select { (_x getVariable ["earthworks_links", -1]) isEqualType [] };

    if (_trenches isNotEqualTo []) then { _done set [0, true] };
    if (_trenches findIf { (_x getVariable "earthworks_links") findIf { !isNull _x && {({ !isNull _x && {_x getVariable ["earthworks_built", false]} } count (_x getVariable ["earthworks_arms", []])) > 1} } >= 0 } >= 0) then { _done set [1, true] };
    if (earthworks_set_simple || {(missionNamespace getVariable ["earthworks_fobs", []]) findIf { !isNull _x } >= 0}) then { _done set [2, true] };
    if (_built findIf {
        private _id = _x getVariable ["earthworks_def", ""];
        _id in ["NestHMG", "NestGMG", "GunHMG"] || {((earthworks_defs get _id) get "category") in ["Sandbags", "Positions"]}
    } >= 0) then { _done set [3, true] };
    // the last two cannot be done when the feature is switched off in the addon options
    if (earthworks_aiBusy || {!earthworks_set_ai}) then { _done set [4, true] };
    if (earthworks_set_simple || earthworks_set_infinite || {vehicles findIf { [_x] call earthworks_fnc_isTruck && {(_x getVariable ["earthworks_truck", earthworks_set_truck]) < earthworks_set_truck} } >= 0}) then { _done set [5, true] };

    if (_done select _current) then {
        [(_tasks select _current) select 0, "SUCCEEDED"] call BIS_fnc_taskSetState;
        diag_log format ["[earthworks] training: task %1 succeeded", _current + 1];
        _current = _current + 1;
        if (_current < count _tasks) then {
            sleep 2;
            [_current] call _start;
        };
    };
    sleep 0.5;
};

sleep 3;
hint "Training complete.\n\nThe mission goes on. Everything stays free to play: keep digging and building as long as you like.";
diag_log "[earthworks] training: complete";