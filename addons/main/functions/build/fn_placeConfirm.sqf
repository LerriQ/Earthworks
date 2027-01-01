/* earthworks_fnc_placeConfirm  (client) - sends the blueprint to the server. Params: [keep placing?] */
params ["_shift"];
private _reason = earthworks_pl get "reason";
if (_reason != "") exitWith { [_reason, true] call earthworks_fnc_notify };
private _def = earthworks_pl get "def";
if ((_def get "link") > 0) exitWith {
    playSoundUI ["addItemOK", 0.8];
    if (isNull (earthworks_pl getOrDefault ["linkA", objNull])) then {
        earthworks_pl set ["linkA", earthworks_pl get "linkSee"];
        earthworks_pl set ["links", [0]];            // scrolling: the next way (earthworks_fnc_placeWheel)
    } else {
        ["earthworks_srvLink", [earthworks_pl get "plan", player]] call CBA_fnc_serverEvent;
        earthworks_pl set ["linkA", objNull];
        earthworks_pl set ["links", []];
    };
    { earthworks_pl set _x } forEach [["linkB", objNull], ["linkSee", objNull], ["routes", []], ["seen", []], ["plan", []], ["reason", "-"], ["checked", diag_tickTime + 0.25]];
};
if (earthworks_pl get "upgrade") then {
    ["earthworks_srvUp", [_def get "id"] + (earthworks_pl get "up") + [player]] call CBA_fnc_serverEvent;
    earthworks_pl set ["seen", []];
} else { if (earthworks_pl get "trench") then {
    ["earthworks_srvRun", [_def get "id", (earthworks_pl get "plan") select [0, earthworks_pl get "count"], player]] call CBA_fnc_serverEvent;
} else {
    (earthworks_pl get "pose") params ["_pos", "_dir", "_up"];
    ["earthworks_srvPlace", [_def get "id", _pos, _dir, _up, player]] call CBA_fnc_serverEvent;
} };
playSoundUI ["addItemOK", 0.8];
// walls and trenches are built in runs, so keep going until the player cancels
private _run = (earthworks_pl get "trench" && {!((_def get "piece") in ["foxhole", "vehicle", "vehicleT"])} && {(_def get "mirror") == ""}) || {(_def get "snap") > 0} || {earthworks_pl get "upgrade"};
if (_run || _shift) then {
    earthworks_pl set ["reason", "Placing..."];
    earthworks_pl set ["checked", diag_tickTime + 0.25];
} else {
    call earthworks_fnc_placeEnd;
};
