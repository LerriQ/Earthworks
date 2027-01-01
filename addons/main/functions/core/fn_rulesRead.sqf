/*
 * earthworks_fnc_rulesRead - makes what the settings say about single things quick to look up. Called whenever one of them changes
 * earthworks_whoSet: has any segment of the wheel a rule of its own?   earthworks_leftOut: [id, ...] that the wheel does not show
 * earthworks_swap: class (small letters) -> [class for BLUFOR, OPFOR, Independent], see earthworks_fnc_partClass
 */
if (isNil "earthworks_cats") exitWith {};
private _get = { missionNamespace getVariable [_this, ""] };
private _split = { params ["_text", "_by"]; ((_text splitString _by) apply { trim _x }) - [""] };

private _words = ([("earthworks_set_leaveOut" call _get), ",;"] call _split) apply { toLower _x };
earthworks_leftOut = [];
if (_words isNotEqualTo []) then {
    {
        private _cat = _x;
        {
            _x params ["_label", "_ids"];
            {
                private _names = [_x, (earthworks_defs get _x) get "name", _label] apply { toLower _x };
                if (_names findIf { _x in _words } >= 0) then { earthworks_leftOut pushBackUnique (_ids#_forEachIndex) };
            } forEach _ids;
        } forEach (_cat#5);
    } forEach earthworks_cats;
};
earthworks_whoSet = earthworks_leftOut isNotEqualTo [] || {(earthworks_cats findIf { (missionNamespace getVariable ["earthworks_who_" + (_x#0), 0]) != 0 }) >= 0};

earthworks_swap = createHashMap;
private _known = { private _ok = isClass (configFile >> "CfgVehicles" >> _this); if (!_ok) then { diag_log text format ["[Earthworks] settings: there is no object of the class '%1', Arma's own is used", _this] }; _ok };
{
    _x params ["_setting", "_old"];
    private _new = [(_setting call _get), ",;"] call _split;
    if (_new isEqualTo []) then { continue };
    // one class for everybody, or one for every side. One that does not exist stays what it was
    private _list = [0, 1, 2] apply { private _c = _new select (_x min (count _new - 1)); if (_c call _known) then { _c } else { _old#_x } };
    { earthworks_swap set [toLower _x, _list] } forEach _old;
} forEach [
    ["earthworks_set_gunMG", ["B_HMG_01_high_F", "O_HMG_01_high_F", "I_HMG_01_high_F"]],
    ["earthworks_set_gunGMG", ["B_GMG_01_high_F", "O_GMG_01_high_F", "I_GMG_01_high_F"]],
    ["earthworks_set_gunAT", ["B_static_AT_F", "O_static_AT_F", "I_static_AT_F"]],
    ["earthworks_set_gunAA", ["B_static_AA_F", "O_static_AA_F", "I_static_AA_F"]],
    ["earthworks_set_gunMortar", ["B_Mortar_01_F", "O_Mortar_01_F", "I_Mortar_01_F"]]
];
{
    ([_x, "="] call _split) params [["_old", ""], ["_new", ""]];
    if (_old != "" && {_new != ""} && {_new call _known}) then { earthworks_swap set [toLower _old, [_new, _new, _new]] };
} forEach ([("earthworks_set_swap" call _get), ",;"] call _split);
