/*
 * earthworks_fnc_aceInit  (client, only with ACE's interaction menu)
 * Adds a "Earthworks" node to the self-interaction menu. Added to the class, so it survives respawn
 * and unit switching. ACE hides the node while none of its entries is available.
 */
private _defs = call earthworks_fnc_actionDefs;
private _icon = { format ["\z\earthworks\addons\main\data\icons\%1_ca.paa", _this] };
private _root = ["earthworks_menu", "Earthworks", "trench" call _icon, {}, { true }] call ace_interact_menu_fnc_createAction;
["CAManBase", 1, ["ACE_SelfActions"], _root, true] call ace_interact_menu_fnc_addActionToClass;
{
    _x params ["_id", "_title", "_image", ["_modifier", {}]];
    (_defs get _id) params ["_statement", "_condition"];
    private _action = [
        "earthworks_" + _id, _title, _image call _icon,
        { _target call (_this#2#0) },
        { _target call (_this#2#1) },
        {}, [_statement, compile _condition], { [0, 0, 0] }, 2, [false, false, false, false, false], _modifier
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 1, ["ACE_SelfActions", "earthworks_menu"], _action, true] call ace_interact_menu_fnc_addActionToClass;
} forEach [
    ["wheel", "Build wheel", "sandbag"],
    ["dig", "Dig / build", "trench_straight"],
    ["dismantle", "Dismantle", "trench_end"],
    ["climb", "Climb out of the trench", "trench_straight"],
    ["rearm", "Rearm from ammo crate", "weapon"],
    ["supply", "Supplies", "support", {
        params ["", "", "", "_data"];
        if (earthworks_supplyAct isNotEqualTo []) then { _data set [1, earthworks_supplyAct#3] };
    }],
    ["deploy", "Travel", "hideout", {
        params ["", "", "", "_data"];
        if (earthworks_deployAct isNotEqualTo []) then { _data set [1, earthworks_deployAct#2] };
    }],
    ["order", "Order squad to build", "hesco"],
    ["stop", "Squad: stop building", "obstacle"]
];
// at the Deployment Point itself
["earthworks_deploy_point", 0, [], [
    "earthworks_deploy", "Deploy to a hideout...", "hideout" call _icon,
    { [_target] call earthworks_fnc_deployOpen },
    { earthworks_set_deploy && {_target in ([side group _player] call earthworks_fnc_deploySigns)} },
    {}, [], { [0, 0, 0.8] }, 4, [false, false, false, false, false],
    { params ["_target", "", "", "_data"]; _data set [1, ([_target] call earthworks_fnc_deployFrom)#2] }
] call ace_interact_menu_fnc_createAction, true] call ace_interact_menu_fnc_addActionToClass;
