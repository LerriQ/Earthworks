/*
 * earthworks_fnc_siteOverlap
 * Would a structure overlap another blueprint or structure? Unfinished ones are still mostly
 * underground, so rays cannot see them. Returns true / false
 * Params: [definition, position ASL, radius, wall it is joined to]
 */
params ["_def", "_pos", "_radius", ["_joined", objNull]];
private _isNet = { (_this get "parts") findIf { !("CamoNet" in str (_x#0) || {(_x#0) isEqualTo "earthworks_bush"}) } < 0 };        // nothing but nets or bushes
if (_def call _isNet) exitWith { false };
private _onTrench = earthworks_sites findIf {
    // finished trenches may hold things, planned ones will still be dug here
    !isNull _x && {(_x getVariable ["earthworks_links", -1]) isEqualType []} && {isNull ((_x getVariable ["earthworks_parts", []]) param [0, objNull])}
    && {_x distance2D _pos < 14} && {
        (_x getVariable "earthworks_pose") params ["_tp", "_td", "_tu"];
        private _corr = [(earthworks_defs get (_x getVariable "earthworks_def")) get "piece", _tp, _td, _tu] call earthworks_fnc_trenchFoot;
        ([_pos#0, _pos#1, _corr] call earthworks_fnc_corridorDist) < 0.5
    }
} >= 0;
// a bare tripod weapon belongs inside finished bunkers and towers
private _bare = (_def get "parts") findIf {
    private _c = _x#0;
    if (_c isEqualType []) then { _c = _c#0 };
    !(_c isKindOf ["StaticWeapon", configFile >> "CfgVehicles"])
} < 0;
_onTrench || {earthworks_sites findIf {
    !isNull _x && {(_x getVariable ["earthworks_links", -1]) isEqualTo -1} && {
        private _p = (_x getVariable "earthworks_pose")#0;
        private _od = earthworks_defs get (_x getVariable "earthworks_def");
        private _d = _p distance2D _pos;
        private _r = _radius min (_x getVariable ["earthworks_radius", 2]);
        abs ((_p#2) - (_pos#2)) < 1.2 && {!(_od call _isNet)} && {
            if (_bare && {_x getVariable ["earthworks_built", false]} && {(_od get "category") != "Emplacements"}) exitWith { false };
            if (_x == _joined) then { _d < 0.3 * ((_def get "snap") min (_od get "snap")) }
            else { _d < 0.6 || {!(_x getVariable ["earthworks_built", false]) && {_d < 0.7 * _r}} }
        }
    }
} >= 0}
