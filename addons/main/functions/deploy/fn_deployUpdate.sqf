/*
 * earthworks_fnc_deployUpdate  (window open, twice a second) - brings the list up to date and keeps the choice
 * Params: [only the text below? (another row was chosen)]
 */
params [["_chosen", false]];
private _disp = uiNamespace getVariable ["earthworks_deployDisplay", displayNull];
if (isNull _disp || {earthworks_dw getOrDefault ["busy", false]}) exitWith {};
private _from = earthworks_dw get "from"; private _back = earthworks_dw get "back";
private _side = side group player;
private _box = _disp displayCtrl 10;
private _why = "";
if (!_chosen) then {
    // walked away, or the place is gone
    _why = if (_back) then { ["You have left the hideout", ""] select ([player, _from] call earthworks_fnc_deployIn) } else {
        if (isNull _from) then { "The Deployment Point is gone" } else { ["You have left the Deployment Point", ""] select (player distance _from < 7) }
    };
    if (_why == "") then { _why = [player] call earthworks_fnc_deployCan };
    // (enemies near by: as fresh as possible while somebody is looking)
    if (diag_tickTime > (earthworks_dw get "next")) then { earthworks_dw set ["next", diag_tickTime + 2]; ["earthworks_srvDeployState", []] call CBA_fnc_serverEvent };
};
if (_why != "") exitWith { _disp closeDisplay 2; [_why, true] call earthworks_fnc_notify };
private _list = if (_chosen) then { earthworks_dw get "rows" } else { ([_from] call earthworks_fnc_deployFrom)#1 };
private _foe = { !isNull _x && {str _side in (([_x, _from] select _back) getVariable ["earthworks_deployFoes", []])} };
if (!_chosen) then {
    private _rows = _list apply {
        private _d = player distance2D _x;
        [[_x] call earthworks_fnc_deployName, mapGridPosition _x, if (_d < 1000) then { format ["%1 m", 10 * round (_d / 10)] } else { format ["%1 km", (_d / 1000) toFixed 1] }, ["Ready", "Enemy near by"] select (call _foe)]
    };
    if (_rows isNotEqualTo (earthworks_dw get "shown") || {_list isNotEqualTo (earthworks_dw get "rows")}) then {
        private _was = [] call earthworks_fnc_deployChosen;
        earthworks_dw set ["busy", true];
        lnbClear _box;
        {
            _box lnbAddRow _x;
            private _bad = (_x#3) != "Ready";
            _box lnbSetColor [[_forEachIndex, 3], [[0.61, 0.88, 0.54, 1], [1, 0.48, 0.36, 1]] select _bad];
            for "_c" from 0 to 2 do { _box lnbSetColor [[_forEachIndex, _c], [1, 1, 1, [1, 0.6] select _bad]] };
        } forEach _rows;
        earthworks_dw set ["rows", _list]; earthworks_dw set ["shown", _rows];
        // the same as before, otherwise the nearest one where nobody is in the way
        private _i = _list find _was;
        if (_i < 0) then { _i = _list findIf { !(call _foe) } };
        if (_list isNotEqualTo []) then { _box lnbSetCurSelRow (_i max 0) };
        earthworks_dw set ["busy", false];
    };
};
private _to = [] call earthworks_fnc_deployChosen;
private _blocked = !isNull _to && { private _x = _to; call _foe };
private _mates = count ([player] call earthworks_fnc_deployParty) - 1;
private _text = switch (true) do {
    case (_list isEqualTo []): { ["There is no finished hideout to deploy to.<br/>Build a Command Post at a trench.", "There is no Deployment Point any more."] select _back };
    case (_blocked): { format ["<t color='#ff7a5c'>Enemies within %1 m of the hideout: nobody can %2.</t>", round earthworks_set_deployEnemy, ["get in", "get out this way"] select _back] };
    case (_mates > 0): { format ["%1 AI %2 of your group within 15 m come%3 along.", _mates, ["soldiers", "soldier"] select (_mates == 1), ["", "s"] select (_mates == 1)] };
    default { "You go alone. Other players have to use it themselves." };
};
(_disp displayCtrl 50) ctrlSetStructuredText parseText _text;
(_disp displayCtrl 60) ctrlEnable (!isNull _to && !_blocked);
