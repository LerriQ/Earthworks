/*
 * earthworks_fnc_scan  (client, 4x per second)
 * Looks for things to work on, so the action conditions stay cheap.
 */
private _unit = player;
if (diag_tickTime > earthworks_nearT || {count earthworks_sites != earthworks_nearN}) then {
    earthworks_nearT = diag_tickTime + 1.5; earthworks_nearN = count earthworks_sites;
    private _c = positionCameraToWorld [0, 0, 0];
    earthworks_near = earthworks_sites select { !isNull _x && {_x distance2D _c < 380 || {_x distance2D _unit < 250}} };
};
earthworks_daylight = (getLighting#1) > 200;     // night 0.2, noon 85000 (in the Draw3D event the scale is another one)
earthworks_target = objNull;
earthworks_lookSite = objNull;
earthworks_ammoNear = false;
earthworks_openSites = 0;
earthworks_inTrench = false;
earthworks_deployAct = [];
earthworks_visible = [];
if (!alive _unit) exitWith {};
if (vehicle _unit == _unit) then {
    private _p = getPosASL _unit;
    private _cell = earthworks_cells getOrDefault [[floor (_p#0 / earthworks_cellSize), floor (_p#1 / earthworks_cellSize)], []];
    if (_cell isNotEqualTo []) then { [_unit, (_p call earthworks_fnc_origHeight) - (_p#2), _cell#2] call earthworks_fnc_backOnFloor };
};
earthworks_supplyAct = [_unit] call earthworks_fnc_supplyTarget;
if (earthworks_supplyAct isNotEqualTo []) then {
    _unit setUserActionText [_unit getVariable ["earthworks_supplyAction", -1], "<t color='#f0b040'>" + (earthworks_supplyAct#3) + "</t>"];
};
if (vehicle _unit != _unit) exitWith {};
private _p = getPosASL _unit;
private _cell = earthworks_cells getOrDefault [[floor (_p#0 / earthworks_cellSize), floor (_p#1 / earthworks_cellSize)], []];
earthworks_inTrench = _cell isNotEqualTo [] && {(_p call earthworks_fnc_origHeight) - (_p#2) > 0.7} && {([_p#0, _p#1, _cell#2] call earthworks_fnc_corridorDist) < 0};

private _side = side group _unit;
private _aim = cursorObject;
[_unit, _side, _aim] call earthworks_fnc_deployScan;
if (earthworks_deployAct isNotEqualTo []) then {
    _unit setUserActionText [_unit getVariable ["earthworks_deployAction", -1], "<t color='#f0b040'>" + (earthworks_deployAct#2) + "</t>"];
};
private _best = 1e9; private _look = 1e9;
{
    private _root = _x;
    if (!isNull _root) then {
        private _d = _root distance2D _unit;
        if (_d < 200) then {
            private _mine = _root getVariable ["earthworks_side", sideUnknown] in [_side, sideUnknown];     // (nobody's: placed in the editor)
            private _r = _root getVariable ["earthworks_radius", 2];
            private _built = _root getVariable ["earthworks_built", false];
            private _parts = _root getVariable ["earthworks_parts", []];
            if (_mine && !_built) then {
                earthworks_openSites = earthworks_openSites + 1;
                if (_d < 45 + _r) then { earthworks_visible pushBack [_d, _root] };
            };
            private _edge = _d - _r;
            if (_edge < 3) then {
                if (_mine && _edge < _best) then {
                    private _hurt = _built && {_root getVariable ["earthworks_links", -1] isEqualTo -1}
                        && {_parts findIf { isNull _x || {!alive _x} || {damage _x > 0.05} } >= 0};
                    if (!_built || _hurt) then { _best = _edge; earthworks_target = _root };
                };
                if (_mine && _built && {_root getVariable ["earthworks_ammo", false]}
                    // in a hideout, not on top of it or in the trench beside it
                    && {(_root getVariable ["earthworks_links", -1]) isEqualTo -1 || {(_p call earthworks_fnc_origHeight) - (_p#2) > 1.9}}) then { earthworks_ammoNear = true };
                private _on = !isNull _aim && {_aim in _parts || {(_aim getVariable ["earthworks_root", objNull]) isEqualTo _root}};
                private _inside = (_root getVariable ["earthworks_links", -1]) isEqualType [] && {_d < 3.2};
                // what the player looks at beats the trench around them
                private _rank = if (_on) then { _d - 1000 } else { _d };
                if ((_on || _inside) && _rank < _look) then { _look = _rank; earthworks_lookSite = _root };
            };
        };
    };
} forEach earthworks_near;
// a net is hard to aim at: whoever stands below it and looks up means the net
if (!isNull earthworks_lookSite && {_look > -500} && {(getCameraViewDirection _unit)#2 > 0.45}) then {
    private _net = ([earthworks_lookSite, 0] call earthworks_fnc_upHas) select { _x getVariable ["earthworks_built", false] };
    if (_net isNotEqualTo []) then { earthworks_lookSite = _net#0 };
};
if (count earthworks_visible > 25) then {
    // sites cannot be sorted directly, so sort by distance and index
    private _order = [];
    { _order pushBack [_x#0, _forEachIndex] } forEach earthworks_visible;
    _order sort true;
    earthworks_visible = (_order select [0, 25]) apply { earthworks_visible select (_x#1) };
};
if !([_unit] call earthworks_fnc_hasTool) then { earthworks_target = objNull; earthworks_lookSite = objNull };
