/*
 * earthworks_fnc_edenMan  (editor, right click on a soldier) - puts the selected soldiers on the firing steps
 * Everybody takes the nearest free place on the side he is looking to.
 */
private _men = (get3DENSelected "object") select { _x isKindOf "CAManBase" };
{ { if (_x isKindOf "CAManBase") then { _men pushBackUnique _x } } forEach units _x } forEach (get3DENSelected "group");
if (_men isEqualTo []) exitWith { ["Earthworks: select soldiers first", 1] call BIS_fnc_3DENNotification };
private _places = [];
{
    if (isNull _x) then { continue };
    (_x getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
    private _name = (earthworks_defs get (_x getVariable "earthworks_def")) get "piece";
    private _piece = earthworks_pieces get _name;
    private _list = +(_piece get "places");
    // room on both steps
    if (_name in ["short", "covered"] || {"straight" in _name}) then { { _list pushBackUnique [-(_x#0), _x#1, (_x#2) + 180, _x#3] } forEach +_list };
    private _basis = [_dir, _up] call earthworks_fnc_basis;
    { _x params ["_px", "_py", "_pd", ["_h", -(_piece get "depth")]]; _places pushBack [[_pos, _basis, [_px, _py, _h + 0.02]] call earthworks_fnc_toWorld, (_dir + _pd + 360) mod 360] } forEach _list;
} forEach earthworks_sites;
private _others = ((all3DENEntities#0) select { _x isKindOf "CAManBase" }) - _men;
_places = _places select { private _p = _x#0; _others findIf { (getPosASL _x) distance _p < 0.8 } < 0 };
earthworks_edenJob = [_men, _places, 0];
collect3DENHistory {
    earthworks_edenJob params ["_men", "_places"];
    {
        private _man = _x;
        private _best = 100; private _i = -1;
        {
            _x params ["_p", "_d"];
            private _s = (_man distance2D _p) + ([0, 30] select (cos (_d - getDir _man) < 0.1));
            if (_s < _best) then { _best = _s; _i = _forEachIndex };
        } forEach _places;
        if (_i >= 0) then {
            (_places deleteAt _i) params ["_p", "_d"];
            _man set3DENAttribute ["rotation", [0, 0, _d]];
            _man set3DENAttribute ["position", [_p#0, _p#1, (_p#2) - getTerrainHeightASL _p]];
        } else { earthworks_edenJob set [2, (earthworks_edenJob#2) + 1] };
    } forEach _men;
};
private _left = earthworks_edenJob#2;
if (_left == 0) then { [format ["Earthworks: %1 soldiers in position", count _men], 0] call BIS_fnc_3DENNotification } else {
    [format ["Earthworks: %1 soldiers in position, no free place within 100 m for %2", count _men - _left, _left], 1] call BIS_fnc_3DENNotification
};