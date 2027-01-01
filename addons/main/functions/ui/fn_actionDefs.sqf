/*
 * earthworks_fnc_actionDefs  (client) - what the scroll menu and the ACE menu have in common.
 * Returns a hashmap: id -> [statement, condition]. In a condition _this is the unit with the action.
 */
private _own = "_this == player && {!earthworks_placing} && {!earthworks_working} && {vehicle _this == _this} && ";
createHashMapFromArray [
    ["dig", [{ [earthworks_target, 1] call earthworks_fnc_workStart }, _own + "{!isNull earthworks_target}"]],
    ["wheel", [{ call earthworks_fnc_openWheel }, _own + "{[_this] call earthworks_fnc_canUseWheel}"]],
    ["dismantle", [{ [earthworks_lookSite, -1] call earthworks_fnc_workStart }, _own + "{!isNull earthworks_lookSite}"]],
    ["rearm", [{ [player] call earthworks_fnc_rearm }, _own + "{earthworks_ammoNear}"]],
    ["deploy", [{ if (earthworks_deployAct isNotEqualTo []) then { [earthworks_deployAct#0] call earthworks_fnc_deployOpen } }, _own + "{earthworks_deployAct isNotEqualTo []}"]],
    ["climb", [{
        private _to = [player, getDir player] call earthworks_fnc_climbSpot;
        if (_to isEqualTo []) then { ["No room to climb out here", true] call earthworks_fnc_notify } else { [player, _to] call earthworks_fnc_climb };
    }, _own + "{earthworks_set_climb} && {earthworks_inTrench}"]],
    ["order", [{ [true] call earthworks_fnc_aiOrder },
        "_this == player && {earthworks_set_ai} && {!earthworks_aiBusy} && {!earthworks_placing} && {leader _this == _this} && {earthworks_openSites > 0} && {({alive _x && {!isPlayer _x}} count units _this) > 0}"]],
    ["stop", [{ [false] call earthworks_fnc_aiOrder }, "_this == player && {earthworks_aiBusy}"]],
    ["supply", [{ private _a = [player] call earthworks_fnc_supplyTarget; if (_a isNotEqualTo []) then { ["earthworks_srvSupply", [_a#0, _a#1, _a#2, player]] call CBA_fnc_serverEvent } },
        "_this == player && {earthworks_supplyAct isNotEqualTo []}"]]
]
