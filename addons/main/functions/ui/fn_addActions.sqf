/* earthworks_fnc_addActions  (client) - scroll menu entries. Params: [unit] */
params ["_unit"];
// respawning copies variables but not actions, so remember which body the actions belong to
if (!local _unit || {(_unit getVariable ["earthworks_actions", objNull]) isEqualTo _unit}) exitWith {};
_unit setVariable ["earthworks_actions", _unit];
private _defs = call earthworks_fnc_actionDefs;
private _add = {
    params ["_id", "_title", "_priority", "_showWindow", ["_radius", 2]];
    (_defs get _id) params ["_statement", "_condition"];
    _unit addAction [_title, _statement, nil, _priority, _showWindow, true, "", "earthworks_set_scroll && {" + _condition + "}", _radius]
};
["dig", "<t color='#f0b040'>Dig / build</t>", 6, true] call _add;
["wheel", "<t color='#f0b040'>Build wheel</t>", 0.8, false] call _add;
["dismantle", "<t color='#e06040'>Dismantle</t>", 0.7, false] call _add;
["rearm", "<t color='#f0b040'>Rearm from ammo crate</t>", 5, true] call _add;
["climb", "<t color='#f0b040'>Climb out of the trench</t>", 0.65, false] call _add;
["order", "<t color='#80c0ff'>Order squad to build</t>", 0.75, false] call _add;
["stop", "<t color='#80c0ff'>Squad: stop building</t>", 0.75, false] call _add;
_unit setVariable ["earthworks_deployAction", ["deploy", "Deploy to a hideout...", 5.5, true] call _add];
_unit setVariable ["earthworks_supplyAction", ["supply", "Supplies", 4, false, 12] call _add];
