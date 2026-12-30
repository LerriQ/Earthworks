/*
 * earthworks_fnc_linkFind - all good ways to join two trench nodes, checked on the ground
 * Takes a moment: call it from scheduled code where somebody is playing, earthworks_fnc_linkFrame does.
 * Params: [node A, node B, how many ways, ignored objects, 1 = trench, 2 = tunnel (earthworks_fnc_linkTunnel)]
 * Returns: [[sections, see earthworks_fnc_linkRoute, ...], reason why there is none]
 */
params ["_na", "_nb", ["_count", 4], ["_ignore", []], ["_kind", 1]];
if (isNull _na || {isNull _nb} || {_na == _nb}) exitWith { [[], "Look at another trench"] };
(_na getVariable "earthworks_node") params ["_a", "_baseA"]; (_nb getVariable "earthworks_node") params ["_b", "_baseB"];
private _d = _a distance2D _b;
private _max = [earthworks_linkMax, earthworks_linkMaxTunnel] select (_kind == 2);
if (_d > _max) exitWith { [[], format ["Too far apart: %1 m, at most %2 m", round _d, _max]] };
private _stairs = { ((_x getVariable "earthworks_node") param [3, 0]) == 0 } count [_na, _nb];
if (_kind == 2 && {_d < ([2.9, 8.5, 11] select _stairs)}) exitWith { [[], ["Too close together", "Too close together: the entrance needs 6 m", "Too close together: both entrances need 6 m"] select _stairs] };
private _fa = [_na] call earthworks_fnc_nodeFree; private _fb = [_nb] call earthworks_fnc_nodeFree;
if (_fa isEqualTo [] || {_fb isEqualTo []}) exitWith { [[], "No room for another section at this node"] };
private _good = []; private _why = "";
{
    private _tries = 0; private _most = [14, 45] select _x;
    {
        if (isNull _na || {isNull _nb}) exitWith {};
        private _list = if (_kind == 2) then { [_na, _nb, _x] call earthworks_fnc_linkTunnel } else { [[_a, _na, _baseA], [_b, _nb, _baseB], _x] call earthworks_fnc_linkRoute };
        private _r = [_list, _ignore] call earthworks_fnc_linkCheck;
        if (_r == "") then { _good pushBack _list } else { if (_why == "") then { _why = _r } };
        _tries = _tries + 1;
        if (count _good >= _count || {_tries >= _most}) exitWith {};
    } forEach (if (_kind == 2) then { [_na, _nb, _x] call earthworks_fnc_tunnelWays } else { [_a, _baseA, _fa, _b, _baseB, _fb, _x] call earthworks_fnc_linkWays });
    if (_good isNotEqualTo []) exitWith {};
} forEach [false, true];
if (_good isEqualTo [] && {_why == ""}) then { _why = "No way there with corners a trench can have. Try the next node" };
[_good, _why]
