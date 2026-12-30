/*
 * earthworks_fnc_linkFrame  (client, every frame while joining trenches)
 * First click: one end. Then the way to the node he looks at is searched for in the background and shown, the
 * second click places it. earthworks_pl: linkSee = node he looks at, linkA / linkB = chosen ones, routes = ways found
 */
private _unit = earthworks_pl get "unit";
private _side = side group _unit;
private _now = diag_tickTime;
private _na = earthworks_pl getOrDefault ["linkA", objNull];
private _kind = (earthworks_pl get "def") get "link";
private _fresh = _now > (earthworks_pl get "checked");
if (_fresh) then {
    earthworks_pl set ["checked", _now + 0.1];
    // the node nearest to the middle of the screen
    private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
    private _view = _eye vectorFromTo AGLToASL positionCameraToWorld [0, 0, 10];
    private _best = 0; private _see = objNull;
    {
        private _n = _x#1;
        private _p = ((_n getVariable "earthworks_node")#0) vectorAdd [0, 0, 0.3];
        private _off = acos (-1 max (1 min (_view vectorDotProduct (_eye vectorFromTo _p)))) - 3 - (1.3 atan2 (_eye vectorDistance _p));
        if (_off < _best && {_n != _na} && {([_n] call earthworks_fnc_nodeFree) isNotEqualTo []}) then { _best = _off; _see = _n };
    } forEach ([getPosASL _unit, earthworks_set_reach + ([5, [earthworks_linkMax, earthworks_linkMaxTunnel] select (_kind == 2)] select (!isNull _na)), _side, [[0], [0, 1]] select (_kind == 2)] call earthworks_fnc_nodesNear);
    earthworks_pl set ["linkSee", _see];
    earthworks_pl set ["marks", [["straight", "tunnelentry"] select (_kind == 2), _side, if (isNull _na) then { _see } else { _na }] call earthworks_fnc_nodeMarks];
};
private _see = earthworks_pl getOrDefault ["linkSee", objNull];
private _was = earthworks_pl get "reason";
if (isNull _na) exitWith {
    private _why = ["", ["Look at the end of a trench", "Look at a trench or a tunnel"] select (_kind == 2)] select isNull _see;
    if (_why != _was || _fresh) then {
        earthworks_pl set ["reason", _why]; earthworks_pl set ["plan", []]; earthworks_pl set ["outline", []];
        [] call earthworks_fnc_placeGhosts;
        call earthworks_fnc_placeHelp;
    };
};
// somebody else has built there in the meantime
if (!isNull _na && {([_na] call earthworks_fnc_nodeFree) isEqualTo []}) exitWith { earthworks_pl set ["linkA", objNull]; earthworks_pl set ["linkB", objNull] };

// the other end stays chosen while he looks somewhere else
private _nb = earthworks_pl getOrDefault ["linkB", objNull];
if (!isNull _see && {_see != _nb}) then {
    _nb = _see;
    earthworks_pl set ["linkB", _nb]; earthworks_pl set ["variant", 0]; earthworks_pl set ["routes", []]; earthworks_pl set ["seen", []];
    earthworks_pl set ["why", "Looking for a way"];
    terminate (earthworks_pl getOrDefault ["job", scriptNull]);
    earthworks_pl set ["job", [_na, _nb, _kind] spawn {
        params ["_na", "_nb", "_kind"];
        while { earthworks_placing && {!isNull _na} && {!isNull _nb} && {_nb isEqualTo (earthworks_pl getOrDefault ["linkB", objNull])} && {_na isEqualTo (earthworks_pl getOrDefault ["linkA", objNull])} } do {
            private _objs = (earthworks_pl get "ghosts") apply { _x#0 };
            ([_na, _nb, [6, 4] select (_kind == 2), _objs, _kind] call earthworks_fnc_linkFind) params ["_routes", "_why"];
            // in the middle of a line only one direction is free: perhaps its next node will do
            private _next = false;
            if (_routes isEqualTo [] && {!isNull _nb}) then {
                {
                    private _n = _x#1;
                    if (_n != _na && {_n != _nb}) then { _routes = ([_na, _n, [3, 2] select (_kind == 2), _objs, _kind] call earthworks_fnc_linkFind)#0 };
                    if (_routes isNotEqualTo []) exitWith { _next = true };
                } forEach (([getPosASL _nb, 13, side group player, [[0], [0, 1]] select (_kind == 2)] call earthworks_fnc_nodesNear) select [0, 5]);
            };
            if (earthworks_placing && {_nb isEqualTo (earthworks_pl getOrDefault ["linkB", objNull])}) then { { earthworks_pl set _x } forEach [["routes", _routes], ["why", _why], ["next", _next]] };
            sleep 1.5;          // others may build something there
        };
    }];
};
private _routes = earthworks_pl getOrDefault ["routes", []];
private _plan = []; private _why = "Look at the other end";
if (!isNull _nb) then { _why = earthworks_pl get "why" };
if (_routes isNotEqualTo []) then {
    private _i = (earthworks_pl get "variant") mod count _routes;
    if (_i < 0) then { _i = _i + count _routes };
    earthworks_pl set ["way", _i];
    _plan = _routes#_i; _why = [_plan, _side] call earthworks_fnc_linkRules;
};
// (the colour does not stay on an object that was created this very moment)
if (_fresh) then { { _x params ["_o"]; { _o setObjectTexture [_x, "#(argb,8,8,3)color(0.20,0.39,0.14,1.0,CO)"] } forEach [0, 1] } forEach (earthworks_pl get "ghosts") };
if (_plan isEqualTo (earthworks_pl get "seen") && {_why == _was} && {_plan isNotEqualTo []}) exitWith {};
if (_plan isEqualTo [] && {_why == _was} && {!_fresh}) exitWith {};
earthworks_pl set ["seen", _plan]; earthworks_pl set ["plan", _plan]; earthworks_pl set ["count", count _plan]; earthworks_pl set ["reason", _why];
if (_plan isNotEqualTo []) then { earthworks_pl set ["pose", (_plan#0) select [0, 3]] };
private _objs = (_plan apply { (earthworks_defs get (_x#4)) get "piece" }) call earthworks_fnc_placeGhosts;
private _lines = [];
{
    _x params ["_p", "_d", "_u", "", "_id"];
    private _o = _objs#_forEachIndex;
    _o setVectorDirAndUp [([_d, _u] call earthworks_fnc_basis)#1, _u];
    _o setPosWorld (_p vectorAdd [0, 0, 0.08]);
    _lines append ([earthworks_defs get _id, _p, _d, _u, _side] call earthworks_fnc_outline);
} forEach _plan;
private _high = [0, 0, 0.45];
earthworks_pl set ["outline", _lines + (_lines apply { [_x#0, (_x#0) vectorAdd _high] }) + (_lines apply { _x apply { _x vectorAdd _high } })];
call earthworks_fnc_placeHelp;
