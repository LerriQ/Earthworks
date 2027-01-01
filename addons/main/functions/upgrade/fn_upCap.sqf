/*
 * earthworks_fnc_upCap  (server, or the editor) - nets and sandbags at a corner or crossing, where the sections beside it have them
 * A net as soon as two of the sections have one, sandbags or earth on each side where both neighbours have them.
 * Called when the model of the node or an upgrade changes. earthworks_upCaps of the node: [what stands there, objects]
 */
params ["_node"];
if (isNull _node) exitWith {};
([_node, "earthworks_cap", ["", []]] call earthworks_fnc_nodeGet) params ["_kind", "_pose"];
private _up = earthworks_ups getOrDefault [_kind, createHashMap];
private _heads = (earthworks_pieces getOrDefault [_kind, createHashMap]) getOrDefault ["arms", []];
private _want = [];
if (count _up > 0 && {_heads isNotEqualTo []}) then {
    private _turn = round (((_pose#1) - ((_node getVariable "earthworks_node")#1)) / 30);
    private _arms = [_node, "earthworks_arms", []] call earthworks_fnc_nodeGet;
    private _secs = _heads apply { [_arms#(((_x / 30) + _turn + 24) mod 12), _x + (_pose#1)] };
    if (({ !isNull (_x#0) && {(_x#0) getVariable ["earthworks_net", false]} } count _secs) > 1) then { _want pushBack (_up get "net") };
    private _has = {        // sandbags beside this arm, seen from the node on its right (1) or left (-1)?
        params ["_arm", "_s", "_var"];
        _arm params ["_site", "_h"];
        !isNull _site && {
            private _same = cos (((_site getVariable "earthworks_pose")#1) - _h) > 0;
            (_site getVariable [_var, [false, false]]) select ([1, 0] select (_same isEqualTo (_s > 0)))
        }
    };
    {
        private _var = _x;
        {
            if (_x != "" && {[_secs#_forEachIndex, 1, _var] call _has} && {[_secs#((_forEachIndex + 1) mod count _secs), -1, _var] call _has}) then { _want pushBack _x };
        } forEach (_up get (["sides", "banks"] select _forEachIndex));
    } forEach ["earthworks_par", "earthworks_bank"];
};
(_node getVariable ["earthworks_upCaps", [[], []]]) params ["_key", "_objs"];
private _new = [_want, [[], _pose] select (_want isNotEqualTo [])];
if (_new isEqualTo _key && {_objs findIf { isNull _x } < 0}) exitWith {};
{ deleteVehicle _x } forEach _objs;
_objs = _want apply {
    private _o = createVehicle [_x, ASLToAGL (_pose#0), [], 0, "CAN_COLLIDE"];
    _o allowDamage false;
    [_o, _pose#0, ([_pose#1, _pose#2] call earthworks_fnc_basis)#1, _pose#2] call earthworks_fnc_putDown;
    [_o, _x, _pose#0, true] call earthworks_fnc_upPaint;
    _o
};
_node setVariable ["earthworks_upCaps", [_new, _objs]];
