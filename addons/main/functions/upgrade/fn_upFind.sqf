/*
 * earthworks_fnc_upFind  (client) - which section does the player mean, and which edge of it?
 * The section he looks at, otherwise the one he stands in. The side is the one he looks at, or towards.
 * Params: [unit, objects that do not count]   Returns: [section or objNull, 1 = right, -1 = left]
 */
params ["_unit", ["_ignore", []]];
private _from = AGLToASL positionCameraToWorld [0, 0, 0];
private _to = AGLToASL positionCameraToWorld [0, 0, earthworks_set_reach + 4];
private _aim = _to;
{
    private _o = _x#2;
    if (isNull _o || {!(_o in _ignore) && {!(_o isKindOf "earthworks_up_base")} && {!("ClutterCutter" in typeOf _o)}}) exitWith { _aim = _x#0 };
} forEach lineIntersectsSurfaces [_from, _to, _unit, objNull, true, 8, "ROADWAY", "GEOM"];
private _near = {       // [section, metres to the right of its middle] or []
    params ["_p", "_reach"];
    private _r = [];
    {
        if (!isNull _x && {(_x getVariable ["earthworks_links", -1]) isEqualType []} && {_x distance2D _p < 13} && {_x getVariable ["earthworks_built", false]}) then {
            private _name = (earthworks_defs getOrDefault [_x getVariable ["earthworks_def", ""], createHashMap]) getOrDefault ["piece", ""];
            if ((earthworks_pieces getOrDefault [_name, createHashMap]) getOrDefault ["tunnel", true]) then { continue };
            (_x getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
            private _d = [_p#0, _p#1, [_name, _pos, _dir, _up] call earthworks_fnc_trenchFoot] call earthworks_fnc_corridorDist;
            if (_d < _reach) then { _reach = _d; _r = [_x, ((_p#0) - (_pos#0)) * cos _dir - ((_p#1) - (_pos#1)) * sin _dir] };
        };
    } forEach earthworks_sites;
    _r
};
private _hit = [_aim, 1.9] call _near;
if (_hit isEqualTo []) then {       // seen from the side the look goes through the opening and far into the ground behind it: where does it pass the surface?
    private _dir = _from vectorFromTo _to;
    for "_s" from 1 to (_from distance _aim) step 0.25 do {
        private _p = _from vectorAdd (_dir vectorMultiply _s);
        if ((_p#2) < ([_p#0, _p#1] call earthworks_fnc_origHeight) + 0.05) exitWith { _hit = [_p, 1.2] call _near };
    };
};
if (_hit isEqualTo []) then { _hit = [getPosASL _unit, 0.3] call _near; if (_hit isNotEqualTo []) then { _hit set [1, 0] } };
if (_hit isEqualTo []) exitWith { [objNull, 1] };
_hit params ["_host", "_right"];
if (abs _right < 0.5) then {        // he looks along the trench, at its floor or far away over the edge
    private _dir = (_host getVariable "earthworks_pose")#1; private _look = getCameraViewDirection _unit;
    _right = (_look#0) * cos _dir - (_look#1) * sin _dir;
};
[_host, [-1, 1] select (_right >= 0)]
