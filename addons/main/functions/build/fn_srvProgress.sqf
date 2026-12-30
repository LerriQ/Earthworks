/*
 * earthworks_fnc_srvProgress  (server) - moves a site to a new progress
 * The real objects only exist while the structure is finished. Until then every client shows
 * its own rising preview (earthworks_fnc_siteVisuals), because Arma syncs moved buildings seconds late.
 * Params: [root, progress 0..1]
 */
params ["_root", "_p"];
private _def = earthworks_defs get (_root getVariable "earthworks_def");
private _trench = (_def get "type") == "trench";
// (the server keeps its own copies, see earthworks_fnc_nodeSet)
private _was = _root getVariable ["earthworks_built_srv", false];
_p = 0 max (1 min _p);

if (_was && _p < 1) then {      // somebody started to take it down
    _root setVariable ["earthworks_built_srv", false];
    _root setVariable ["earthworks_built", false, true];
    if (_trench) then { { [_x, true] call earthworks_fnc_srvRemove } forEach ([_root] call earthworks_fnc_upHas) };       // what hangs on it goes first
    private _fn = _def get "onRemoved";
    if (_fn != "") then { [_root] call (missionNamespace getVariable [_fn, {}]) };
    if (!_trench) then {
        // half the work is lost at once, otherwise one stroke down and up would refill a weapon
        _p = _p min 0.5;
        private _parts = _root getVariable "earthworks_parts";
        { if (!isNull _x) then { deleteVehicle _x } } forEach _parts;
        _root setVariable ["earthworks_parts", _parts apply { objNull }, true];
    };
};
_root setVariable ["earthworks_progress_srv", _p];
// (the others only need it every few percent: their previews move softly, and the bar of who digs counts on by itself)
if (_p >= 1 || {_p <= 0.03} || {_was} || {abs (_p - (_root getVariable ["earthworks_progress", 0])) >= 0.045}) then { _root setVariable ["earthworks_progress", _p, true] };
if (_trench) then { [_root, _p] call earthworks_fnc_trenchProgress };

if (_p >= 1 && !_was) then {
    // the host sees a preview at the same place: remove it first, physics objects would collide with it
    {
        if ((_x#0) isEqualTo _root) exitWith {
            { (_x#0) setPosWorld [0, 0, -500]; deleteVehicle (_x#0) } forEach (_x#1);
            _x set [1, []];
        };
    } forEach earthworks_dummies;
    if (!_trench) then { { [_root, _x] call earthworks_fnc_srvPart } forEach (_root getVariable "earthworks_layout") };
    _root setVariable ["earthworks_built_srv", true];
    _root setVariable ["earthworks_built", true, true];
    private _fn = _def get "onBuilt";
    if (_fn != "") then { [_root] call (missionNamespace getVariable [_fn, {}]) };
    if ((_def get "deploy") > 0) then { call earthworks_fnc_deployState };         // (its name)
};
