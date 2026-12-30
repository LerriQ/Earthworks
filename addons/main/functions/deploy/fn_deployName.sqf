/* earthworks_fnc_deployName - what a hideout or a Deployment Point is called in lists and messages. Params: [site or sign] */
params ["_what"];
if (_what isKindOf "earthworks_deploy_point") exitWith {
    private _name = trim (_what getVariable ["earthworks_deployName", ""]);
    if (_name == "") then { "HQ" } else { _name }
};
// (numbered by the server, earthworks_fnc_deployState)
_what getVariable ["earthworks_deployName", (earthworks_defs getOrDefault [_what getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["name", "Hideout"]]
