/*
 * earthworks_fnc_trenchSpan
 * A section that starts at a point (or an existing node) and leads in a direction. If its other end
 * meets an existing node, it is joined to it: that is how loops close. A plain section takes the length that
 * fits, so its end may be up to 1.5 m away from that node.
 * Params: [piece name, start ASL, node there or objNull, heading, front end at the start?, side, may it take another length?]
 * Returns: [origin ASL, heading, up, ends, definition id of the other length or ""]
 *          ends = [[connector, node position ASL, node or objNull, heading from the node], ...], start first
 */
params ["_name", "_a", "_node", "_h", "_flip", "_side", ["_fit", true]];
private _lengths = [earthworks_lengths, earthworks_tunnelLengths] select ((earthworks_pieces get _name) get "tunnel");
_fit = _fit && {_lengths findIf { (_x#2) == _name } >= 0};
private _id = "";
private _conns = (earthworks_pieces get _name) get "connectors";
private _one = count _conns < 2;
private _levels = (earthworks_pieces get _name) get "levels";
// the entrance of a tunnel has one end up here and one down there: the node decides which one is where
if (!isNull _node && {!_one} && {(_levels#0) != (_levels#1)}) then { _flip = (_levels#0) == ((_node getVariable "earthworks_node") param [3, 0]) };
private _len = if (_one) then { 3 } else {
    (_conns#0) params ["_x0", "_y0"]; (_conns#1) params ["_x1", "_y1"];
    sqrt ((_x0 - _x1) ^ 2 + (_y0 - _y1) ^ 2) + 2 * earthworks_arm
};
private _b = [_a#0 + _len * sin _h, _a#1 + _len * cos _h];
_b pushBack (_b call earthworks_fnc_origHeight);
private _other = objNull;
if (!_one) then {
    {
        private _n = _x#1;
        private _np = (_n getVariable "earthworks_node")#0;
        private _hd = _a getDir _np;
        if (_n != _node && {cos (_hd - _h) > 0.9962} && {([_n, _hd + 180] call earthworks_fnc_nodeDir) in ([_n] call earthworks_fnc_nodeFree)}) then {
            private _best = if (_fit) then { [_a distance2D _np, _lengths] call earthworks_fnc_fitLength } else { [] };
            if (_best isEqualTo [] && {(_x#0) > 0.6}) then { continue };
            if (_best isNotEqualTo [] && {(_best#2) != _name}) then { _id = _best#1; _name = _best#2 };
            _other = _n; _b = _np; _h = _hd;
            break;
        };
    } forEach ([_b, [0.6, 1.5] select _fit, _side, [_levels select ([0, 1] select _flip)]] call earthworks_fnc_nodesNear);
};
private _ends = [[[1, 0] select (_flip || _one), _a, _node, _h]];
if (!_one) then { _ends pushBack [[0, 1] select _flip, _b, _other, (_h + 180) mod 360] };
([_name, _a, _b, _flip] call earthworks_fnc_sectionPose) + [_ends, _id]
