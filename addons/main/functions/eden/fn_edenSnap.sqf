/*
 * earthworks_fnc_edenSnap  (editor) - the node a section would join, and how
 * Every free direction of every node nearby is tried; the one that moves and turns it the least wins.
 * New: the place counts, the heading hardly. Moved: both. Only turned: it goes round its node.
 * Params: [object, place and heading after the last time ([] = new)]   Returns: [x, y, heading, [origin, heading, up]] or []
 */
params ["_ent", "_was"];
private _name = (earthworks_defs get getText (configOf _ent >> "earthworks_def")) get "piece";
private _conns = (earthworks_pieces get _name) get "connectors";
if (_conns isEqualTo []) exitWith { [] };
(getPosWorld _ent) params ["_x0", "_y0"]; private _d0 = getDir _ent;
private _one = count _conns < 2;
private _levels = (earthworks_pieces get _name) get "levels";
private _half = if (_one) then { earthworks_arm } else { earthworks_arm + ((_conns#0) distance2D (_conns#1)) / 2 };
private _turned = _was isNotEqualTo [] && {[_x0, _y0] distance2D _was < 0.05};
([[0.005, 3.5], [0.025, 2.6], [0.1, 9]] select (if (_was isEqualTo []) then { 0 } else { [1, 2] select _turned })) params ["_weight", "_reach"];
private _best = 1e6; private _hit = [];
{
    private _node = _x#1;
    // turned on the spot: only the nodes it was joined to
    if (_turned && {abs (((getPosWorld _node) distance2D _was) - _half) > 0.4}) then { continue };
    (_node getVariable "earthworks_node") params ["_np", "_base", "", ["_level", 0]];
    // which end fits here: 0 = the rear one, 1 = the front one
    private _turns = if (_one) then { [0] } else { [0, 1] select { (_levels#(1 - _x)) == _level } };
    {
        private _h = _base + 30 * _x;
        private _d = [(_np#0) + _half * sin _h, (_np#1) + _half * cos _h] distance2D [_x0, _y0];
        if (_d <= _reach) then { {
            private _score = _d + _weight * abs (((_h + 180 * _x - _d0 + 1260) mod 360) - 180);
            if (_score < _best) then { _best = _score; _hit = [_np, _node, (_h + 360) mod 360, _x == 1] };
        } forEach _turns };
    } forEach ([_node] call earthworks_fnc_nodeFree);
} forEach ([[_x0, _y0], _half + _reach, sideUnknown, _levels] call earthworks_fnc_nodesNear);
if (_hit isEqualTo []) exitWith { [] };
_hit params ["_np", "_node", "_h", "_flip"];
private _s = [_name, _np, _node, _h, _flip, sideUnknown, false] call earthworks_fnc_trenchSpan;
[_s#0#0, _s#0#1, _s#1, _s select [0, 3]]