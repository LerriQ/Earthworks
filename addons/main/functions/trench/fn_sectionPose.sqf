/*
 * earthworks_fnc_sectionPose
 * Pose of a section between two nodes. Both ends lie on the original ground, so neighbours always
 * meet and loops close. Params: [piece name, node A (ASL), node B (ASL), front end at A?]
 * Pieces with one end start at node A and lead towards B.
 * Returns: [origin ASL, heading, up]
 */
params ["_name", "_a", "_b", "_flip"];
private _conns = (earthworks_pieces get _name) get "connectors";
if (count _conns == 2) exitWith {
    private _rear = [_a, _b] select _flip; private _front = [_b, _a] select _flip;
    private _mid = (_rear vectorAdd _front) vectorMultiply 0.5;
    private _u = _rear vectorFromTo _front;
    private _rooms = (earthworks_pieces get _name) get "rooms";
    // (tunnels are narrow: they follow the ground in their middle, so that neighbours fit together)
    if (_rooms isNotEqualTo [] && {!((earthworks_pieces get _name) getOrDefault ["tunnel", false])}) exitWith {      // tilted sideways like the ground over the rooms
        private _dir = _rear getDir _front;
        [_mid, _dir, [_mid, _dir, [0, 0], _rooms, ((_front#2) - (_rear#2)) / (_rear distance2D _front)] call earthworks_fnc_roomPlane]
    };
    private _n = [_mid#0, _mid#1, 2] call earthworks_fnc_groundNormal;
    _n = vectorNormalized (_n vectorDiff (_u vectorMultiply (_n vectorDotProduct _u)));
    [_mid, _rear getDir _front, _n]
};
(_conns#0) params ["_cx", "_cy", "_cd"];
private _h = _a getDir _b;
private _rooms = (earthworks_pieces get _name) get "rooms";
if (_rooms isNotEqualTo []) exitWith {
    private _dir = (_h + 180 - _cd + 720) mod 360;
    private _n = [_a, _dir, [_cx + earthworks_arm * sin _cd, _cy + earthworks_arm * cos _cd], _rooms] call earthworks_fnc_roomPlane;
    [[_a, [_dir, _n] call earthworks_fnc_basis, [-_cx - earthworks_arm * sin _cd, -_cy - earthworks_arm * cos _cd, 0]] call earthworks_fnc_toWorld, _dir, _n]
};
private _span = 3.6 max ((earthworks_pieces get _name) get "span");
private _far = [_a#0 + _span * sin _h, _a#1 + _span * cos _h];
_far pushBack (_far call earthworks_fnc_origHeight);
private _u = _a vectorFromTo _far;
private _n = [(_a#0 + _far#0) / 2, (_a#1 + _far#1) / 2, [2, 3.5] select (_span > 8)] call earthworks_fnc_groundNormal;
_n = vectorNormalized (_n vectorDiff (_u vectorMultiply (_n vectorDotProduct _u)));
private _dir = (_h + 180 - _cd + 720) mod 360;
[[_a vectorAdd (_u vectorMultiply earthworks_arm), [_dir, _n] call earthworks_fnc_basis, [-_cx, -_cy, 0]] call earthworks_fnc_toWorld, _dir, _n]
