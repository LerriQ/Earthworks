/* earthworks_fnc_zeusUpdate  (window open) - works out the places for the current choices and shows them in the controls */
private _disp = uiNamespace getVariable ["earthworks_zeusDisplay", displayNull];
if (isNull _disp) exitWith {};
earthworks_zm set ["dirty", false];
earthworks_zm set ["next", diag_tickTime + 2];
private _around = earthworks_zm get "around"; private _space = earthworks_zm get "space"; private _radius = earthworks_zm get "radius"; private _sides = earthworks_zm get "sides"; private _dir = earthworks_zm get "dir";
private _men = [earthworks_zm get "at", _radius, _sides, [earthworks_zm get "groups", []] select _around] call earthworks_fnc_manFind;
private _plan = [_men, earthworks_zm get "at", _dir, _space, 250, earthworks_zm get "under"] call earthworks_fnc_manPlan;
earthworks_zm set ["men", _men]; earthworks_zm set ["plan", _plan];

private _mark = {       // a chosen button is orange
    params ["_idc", "_on"];
    private _c = _disp displayCtrl _idc;
    _c ctrlSetBackgroundColor ([[0, 0, 0, 0.55], [0.77, 0.51, 0.08, 0.95]] select _on);
    _c ctrlSetActiveColor [1, 1, 1, 1];
};
for "_i" from 10 to 18 do { [_i, ((_disp displayCtrl _i) getVariable "earthworks_dir") == _dir] call _mark };
for "_i" from 30 to 32 do { [_i, _around && {((_disp displayCtrl _i) getVariable "earthworks_side") in _sides}] call _mark; (_disp displayCtrl _i) ctrlEnable _around };
for "_i" from 42 to 44 do { [_i, (earthworks_zm get "under") == _i - 42] call _mark };
[35, !_around] call _mark; [36, _around] call _mark;
(_disp displayCtrl 40) cbSetChecked (earthworks_zm get "quick");
(_disp displayCtrl 22) ctrlEnable _around;
private _word = if (_space < 3) then { "Heavily occupied" } else { if (_space < 7) then { "Normally occupied" } else { "Lightly defended" } };
(_disp displayCtrl 21) ctrlSetText format ["%1: a man every %2 m", _word, _space];
(_disp displayCtrl 23) ctrlSetText (if (_around) then { format ["Infantry within %1 m", _radius] } else { format ["Group %1", ((earthworks_zm get "groups") apply { groupId _x }) joinString ", "] });

private _info = switch (true) do {
    case (_men isEqualTo []): { "<t color='#ff7a5c'>No AI infantry found: larger radius or another side</t>" };
    case (_plan isEqualTo []): { "<t color='#ff7a5c'>No free place that looks this way</t>" };
    case (count _plan < count _men): { format ["<t color='#ffc860'>%1 of %2 soldiers find a place</t>", count _plan, count _men] };
    default { format ["<t color='#9be08a'>%1 soldiers, everybody finds a place</t>", count _men] };
};
private _near = 1e6;
{ private _a = _x#1; { if (_x#1 isNotEqualTo _a) then { _near = _near min (_a distance2D (_x#1)) } } forEach _plan } forEach (_plan select [0, 60]);
if (_plan isNotEqualTo [] && {_near < 1e6} && {_near < 0.6 * _space}) then { _info = _info + format ["<br/>They have to stand closer together, up to %1 m", _near toFixed 1] };
(_disp displayCtrl 50) ctrlSetStructuredText parseText _info;
(_disp displayCtrl 60) ctrlEnable (_plan isNotEqualTo []);