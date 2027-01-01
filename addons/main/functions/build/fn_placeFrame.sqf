/* earthworks_fnc_placeFrame  (client, every frame while placing) - moves the preview and checks it */
private _unit = earthworks_pl get "unit";
if (player != _unit || {!alive _unit} || {vehicle _unit != _unit} || {!isNull curatorCamera} || {lifeState _unit == "INCAPACITATED"}) exitWith { call earthworks_fnc_placeEnd };
private _def = earthworks_pl get "def";
if ((_def get "link") > 0) exitWith { call earthworks_fnc_linkFrame };
if (earthworks_pl get "upgrade") exitWith { call earthworks_fnc_upFrame };
private _ghosts = earthworks_pl get "ghosts";
private _objs = _ghosts apply { _x#0 };
private _radius = earthworks_pl get "radius";

// where is the player looking?
private _reach = earthworks_set_reach + _radius;
private _from = AGLToASL positionCameraToWorld [0, 0, 0];
private _to = AGLToASL positionCameraToWorld [0, 0, _reach + 4];
private _aim = [];
// previews do not count, nor the flat helper objects that keep the grass out of trenches
private _seen = { !(_this in _objs) && {_this != _unit} && {isNull _this || {isNull (_this getVariable ["earthworks_root", objNull]) && {!("ClutterCutter" in typeOf _this)}}} };
{
    if ((_x#2) call _seen) exitWith { _aim = _x#0 };
} forEach lineIntersectsSurfaces [_from, _to, _unit, objNull, true, 8, "ROADWAY", "GEOM"];
private _air = _aim isEqualTo [];         // looking at the sky: drop the point to the ground
if (_air) then { _aim = _to };
private _me = getPosASL _unit;
private _flat = [_aim#0 - _me#0, _aim#1 - _me#1, 0];
private _dist = vectorMagnitude _flat;
private _want = (_radius + 1) max (_dist min _reach);
if (_dist < 0.05) then { _flat = [sin getDir _unit, cos getDir _unit, 0]; _dist = 1 };
if (_air || {abs (_want - _dist) > 0.01}) then {
    _aim = [_me#0 + _flat#0 / _dist * _want, _me#1 + _flat#1 / _dist * _want, 0];
    private _hit = lineIntersectsSurfaces [[_aim#0, _aim#1, _me#2 + 1.8], [_aim#0, _aim#1, _me#2 - 12], _unit, _objs param [0, objNull], true, 6, "ROADWAY", "GEOM"];
    private _i = _hit findIf { (_x#2) call _seen };
    _aim set [2, if (_i >= 0) then { (_hit select _i)#0#2 } else { [_aim#0, _aim#1] call earthworks_fnc_origHeight }];
};
private _look = getCameraViewDirection _unit;
private _dir = ((_look#0) atan2 (_look#1)) + (earthworks_pl get "rot");
private _now = diag_tickTime;

if (earthworks_pl get "trench") exitWith {
    private _side = side group _unit;
    private _name = _def get "piece";
    private _plan = [_name, _aim, _dir, earthworks_pl get "variant", _side, earthworks_pl get "flip", _def get "run"] call earthworks_fnc_trenchPlan;
    private _links = (_plan#0#3) select { !isNull (_x#2) };
    // the direction chosen by scrolling belongs to one node, the next one starts with the best guess again
    private _node = (_links param [0, [0, [], objNull]])#2;
    if (_node isNotEqualTo (earthworks_pl get "node")) then {
        earthworks_pl set ["node", _node];
        earthworks_pl set ["checked", 0];
        if ((earthworks_pl get "variant") != 0) then {
            earthworks_pl set ["variant", 0];
            _plan = [_name, _aim, _dir, 0, _side, earthworks_pl get "flip", _def get "run"] call earthworks_fnc_trenchPlan;
            _links = (_plan#0#3) select { !isNull (_x#2) };
        };
    };
    (_plan#0) params ["_pos", "_pdir", "_up"];
    earthworks_pl set ["plan", _plan];
    earthworks_pl set ["pose", [_pos, _pdir, _up]];
    earthworks_pl set ["links", _links];
    // (a section that just reaches another trench has a length of its own)
    private _defs = _plan apply { earthworks_defs get ([_x param [4, ""], _def get "id"] select ((_x param [4, ""]) == "")) };
    _objs = (_defs apply { _x get "piece" }) call earthworks_fnc_placeGhosts;
    // while the preview stands still, one look in a while is enough
    private _same = (_plan apply { [_x#0, _x#1] }) isEqualTo (earthworks_pl get "seen");
    if (_now - (earthworks_pl get "checked") > ([[0.15, 0.3] select (count _plan > 1), 0.6] select _same)) then {
        earthworks_pl set ["seen", _plan apply { [_x#0, _x#1] }];
        earthworks_pl set ["checked", _now];
        private _r = [_def, _pos, _side] call earthworks_fnc_checkRules;
        private _count = 0;
        if (_r == "") then {
            {   // a line is placed as far as it fits
                _x params ["_p", "_d", "_u", "_ends"];
                private _why = [(_defs#_forEachIndex) get "piece", _p, _d, _u, _ends, _def get "maxSlope", _objs] call earthworks_fnc_trenchCheck;
                if (_why != "") exitWith { if (_forEachIndex == 0) then { _r = _why } };
                _count = _count + 1;
            } forEach _plan;
        };
        // the end of another trench is right there, but this section does not meet it
        if (_r in ["Too close to another trench", "Blocks the way out of another trench"] && {(_def get "fits") > 0} && {count (_plan#0#3) > 1}
            && {(([_plan#0#3#1#1, 4, _side] call earthworks_fnc_nodesNear) findIf { !((_x#1) isEqualTo _node) && {([_x#1] call earthworks_fnc_nodeFree) isNotEqualTo []} }) >= 0}) then {
            _r = _r + ". To join them use Connect Trenches";
        };
        earthworks_pl set ["reason", _r];
        earthworks_pl set ["count", _count];
        private _lines = [];
        // most of a trench is under the ground: what sticks out is tinted, so that it stands out from grass and earth
        private _tint = ["#(argb,8,8,3)color(0.50,0.14,0.08,1.0,CO)", "#(argb,8,8,3)color(0.20,0.39,0.14,1.0,CO)"] select (_r == "");
        {
            _x params ["_p", "_d", "_u"];
            _lines append ([_defs#_forEachIndex, _p, _d, _u, _side] call earthworks_fnc_outline);
            private _ghost = _objs select _forEachIndex;
            { _ghost setObjectTexture [_x, _tint] } forEach [0, 1];
        } forEach (_plan select [0, _count max 1]);
        // a second line above the grass, joined at the corners
        private _high = [0, 0, 0.45];
        earthworks_pl set ["outline", _lines + (_lines apply { [_x#0, (_x#0) vectorAdd _high] }) + (_lines apply { _x apply { _x vectorAdd _high } })];
        earthworks_pl set ["marks", [_name, _side, _node] call earthworks_fnc_nodeMarks];
        call earthworks_fnc_placeHelp;
    };
    private _show = (earthworks_pl get "count") max 1;
    {
        if (_forEachIndex < _show && {_forEachIndex < count _plan}) then {
            (_plan select _forEachIndex) params ["_p", "_d", "_u"];
            _x setVectorDirAndUp [([_d, _u] call earthworks_fnc_basis)#1, _u];
            _x setPosWorld (_p vectorAdd [0, 0, 0.08]);
        } else {
            _x setPosWorld [0, 0, -500];
        };
    } forEach _objs;
};
// ordinary structures ------------------------------------------------------------
private _snapLen = _def get "snap";
private _joined = objNull;
if (_snapLen > 0) then {
    // wall ends click together
    private _best = 1.5;
    private _end = [];
    {
        private _root = _x;
        if (!isNull _root && {_root distance2D _aim < 14}) then {
            private _od = earthworks_defs get (_root getVariable ["earthworks_def", ""]);
            if (!isNil "_od" && {(_od get "snap") > 0} && {(_od get "category") == (_def get "category")}) then {
                (_root getVariable "earthworks_pose") params ["_rp", "_rd", "_ru"];
                private _rb = [_rd, _ru] call earthworks_fnc_basis;
                if (_rp distance2D _aim > 0.5 * (_od get "snap")) then { {
                    private _e = _rp vectorAdd ((_rb#0) vectorMultiply (_x * (_od get "snap") / 2));
                    // measure from the end that is about to be joined
                    private _d = (_e distance2D _aim) - _snapLen / 2;
                    if (abs _d < _best) then { _best = abs _d; _end = _e; _joined = _root };
                } forEach [-1, 1] };
            };
        };
    } forEach earthworks_sites;
    if (_end isNotEqualTo []) then {
        private _along = (_end getDir _aim) - 90;
        // nearly straight or 45/90 degree joints click into place
        private _rel = _dir - ((_joined getVariable "earthworks_pose")#1);
        private _step = 45 * round (_rel / 45);
        if (abs (_rel - _step) < 8) then { _dir = _dir - _rel + _step };
        // the wall keeps facing the way the player turned it, the joint stays closed
        private _sgn = [1, -1] select (cos (_dir - _along) < 0);
        private _x2 = _end#0 + _sgn * (cos _dir) * _snapLen / 2;
        private _y2 = _end#1 - _sgn * (sin _dir) * _snapLen / 2;
        _aim = [_x2, _y2, [_x2, _y2] call earthworks_fnc_origHeight];
        if (abs (_aim#2 - _end#2) > 1.2) then { _aim set [2, _end#2] };
    };
};
private _n = [_aim#0, _aim#1, 1 max (_radius * 0.6)] call earthworks_fnc_groundNormal;
private _onGround = abs ((_aim#2) - ([_aim#0, _aim#1] call earthworks_fnc_origHeight)) < 0.25;
private _up = if (earthworks_pl get "level" || !_onGround) then { [0, 0, 1] } else { _n };
private _pos = _aim vectorAdd [0, 0, earthworks_pl get "lift"];
private _basis = [_dir, _up] call earthworks_fnc_basis;
{
    _x params ["_o", "_offset", "_pdir", "_h", ["_size", 1]];
    private _f = ((_basis#1) vectorMultiply cos _pdir) vectorAdd ((_basis#0) vectorMultiply sin _pdir);
    _o setVectorDirAndUp [_f, _up];
    _o setPosWorld ([_pos, _basis, _offset vectorAdd [0, 0, _h]] call earthworks_fnc_toWorld);
    if (_size != 1) then { _o setObjectScale _size };
} forEach _ghosts;
earthworks_pl set ["pose", [_pos, _dir, _up]];

if (_now - (earthworks_pl get "checked") > 0.12) then {
    earthworks_pl set ["checked", _now];
    private _r = [_def, _pos, side group _unit] call earthworks_fnc_checkRules;
    if (_r == "" && {_onGround} && {(_n#2) < cos (_def get "maxSlope")}) then { _r = format ["Too steep: %1 degrees, %2 at most", ceil acos (_n#2), _def get "maxSlope"] };
    if (_r == "" && {_pos#2 < 0.1}) then { _r = "Not in water" };
    if (_r == "" && {[_def, _pos, _radius, _joined] call earthworks_fnc_siteOverlap}) then { _r = "Overlaps another structure" };
    if (_r == "") then { _r = [_def, _pos, _basis, side group _unit, _objs + [_unit], _joined] call earthworks_fnc_spaceCheck };
    earthworks_pl set ["reason", _r];
    earthworks_pl set ["outline", [_def, _pos, _dir, _up, side group _unit] call earthworks_fnc_outline];
    call earthworks_fnc_placeHelp;
};
