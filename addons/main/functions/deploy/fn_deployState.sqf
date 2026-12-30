/*
 * earthworks_fnc_deployState  (server, every 5 s and whenever somebody looks at the list)
 * Gives every hideout for travelling its name ("Command Post 1") and tells everybody for which sides enemies are too close.
 * Both are public variables of the site: the lists of the players need nothing else, also for those who join later.
 */
if (is3DEN || {!earthworks_set_deploy}) exitWith {};
private _all = [sideUnknown, true] call earthworks_fnc_deploySites;
private _owner = { _this getVariable ["earthworks_deploySide", str (_this getVariable ["earthworks_side", sideUnknown])] };
{
    private _root = _x;
    private _for = _root call _owner;
    if (_for == str sideUnknown) then { continue };         // from the editor, and nobody may travel there
    if (isNil { _root getVariable "earthworks_deployName" }) then {
        // the first free number among those that the same players see
        private _names = (_all select { _for == "ANY" || {(_x call _owner) in ["ANY", _for]} }) apply { _x getVariable ["earthworks_deployName", ""] };
        private _base = (earthworks_defs get (_root getVariable "earthworks_def")) get "name";
        private _n = 1;
        while { format ["%1 %2", _base, _n] in _names } do { _n = _n + 1 };
        _root setVariable ["earthworks_deployName", format ["%1 %2", _base, _n], true];
    };
    private _foes = ([west, east, independent, civilian] select { _for in ["ANY", str _x] && {[_root, _x] call earthworks_fnc_deployFoes} }) apply { str _x };
    if (_foes isNotEqualTo (_root getVariable ["earthworks_deployFoes", []])) then { _root setVariable ["earthworks_deployFoes", _foes, true] };
} forEach _all;
