/*
 * earthworks_fnc_edenLink  (editor) - "Connect Trenches" was dropped: it becomes the sections that join the two trench ends
 * on both sides of it. Params: [object, position]
 */
params ["_e", "_p", ["_kind", 1]];
private _plan = []; private _why = "Earthworks: no two trench ends near this place";
// a tunnel connection may also end at a tunnel or at the way out of a hideout, but trenches come first
{
if (_plan isNotEqualTo []) exitWith {};
private _level = _forEachIndex;
// the nodes around it; open ends come first
private _near = ([_p, [25, 35] select (_kind == 2), sideUnknown, _x] call earthworks_fnc_nodesNear) select { ([_x#1] call earthworks_fnc_nodeFree) isNotEqualTo [] };
_near = _near select [0, 10];
private _pairs = [];
{
    _x params ["_d1", "_n1"];
    private _arms1 = ((_n1 getVariable ["earthworks_arms", []]) select { !isNull _x });
    private _i = _forEachIndex;
    {
        _x params ["_d2", "_n2"];
        private _arms2 = ((_n2 getVariable ["earthworks_arms", []]) select { !isNull _x });
        // (not the two ends of the same section)
        if (_forEachIndex > _i && {_arms1 findIf { _x in _arms2 } < 0}) then {
            _pairs pushBack [_d1 + _d2 + 0.5 * ((_n1 getVariable "earthworks_node")#0 distance2D ((_n2 getVariable "earthworks_node")#0)) + 4 * (count _arms1 - 1) + 4 * (count _arms2 - 1), _forEachIndex, _i];
        };
    } forEach _near;
} forEach _near;
_pairs sort true;
{
    ([(_near#(_x#2))#1, (_near#(_x#1))#1, 1, [_e], _kind] call earthworks_fnc_linkFind) params ["_routes", "_reason"];
    if (_routes isNotEqualTo []) exitWith { _plan = _routes#0 };
    if (_forEachIndex == 0 && {_level == 0}) then { _why = "Earthworks: these trenches cannot be joined. " + _reason };
} forEach (_pairs select [0, 6]);
} forEach ([[[0]], [[0], [0, 1]]] select (_kind == 2));
if (_plan isEqualTo []) then { [_why, 1] call BIS_fnc_3DENNotification };
// they are exactly where they belong: earthworks_fnc_edenSync must not move them
earthworks_edenKeep = true;
[_e, _plan apply { ["earthworks_eden_" + (switch (_x#4) do { case "TrenchShort": { "TrenchLen400" }; case "TrenchStraight": { "TrenchLen600" }; case "TunnelShort": { "TunnelLen400" }; case "TunnelStraight": { "TunnelLen600" }; case "TunnelEntrance": { "TunnelLenEntry" }; default { _x#4 } }), _x#0, _x#1, _x#2, true] }, "Connection"] call earthworks_fnc_edenMake;
