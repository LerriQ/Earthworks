/*
 * earthworks_fnc_edenUpDrop  (editor) - a net or a parapet was dropped on a trench: it becomes an attribute of that section
 * Sandbags go on the edge nearer to the place where they were dropped. Params: [what was dropped, "net", "par", "bank" or "bridge"]
 */
params ["_e", "_kind"];
private _p = getPosWorld _e;
private _best = 1.8; private _ent = objNull; private _name = "";
{
    if (_x isKindOf "earthworks_eden_base") then {
        private _piece = (earthworks_defs getOrDefault [getText (configOf _x >> "earthworks_def"), createHashMap]) getOrDefault ["piece", ""];
        if !(_piece in earthworks_ups) then { continue };
        private _q = getPosWorld _x; private _dir = getDir _x;
        private _right = ((_p#0) - (_q#0)) * cos _dir - ((_p#1) - (_q#1)) * sin _dir;
        private _along = abs (((_p#0) - (_q#0)) * sin _dir + ((_p#1) - (_q#1)) * cos _dir);
        private _conns = (earthworks_pieces get _piece) get "connectors";
        private _pit = "vehicle" in _piece;
        if (_pit && {_kind != "net"}) then { continue };
        private _half = if (_pit) then { 7 } else { abs (_conns#0#1) };
        private _d = (abs _right - 2.2) max (_along - _half);
        private _want = switch (_kind) do {
            case "net": { "earthworks_upNet" };
            case "bridge": { if (((earthworks_ups get _piece) get "bridge") == "") then { continue }; "earthworks_upBridge" };
            default {
                private _bank = _kind == "bank";
                if (((earthworks_ups get _piece) get (([["left", "right"], ["bankL", "bankR"]] select _bank) select (_right >= 0))) == "") then { continue };
                ([["earthworks_upL", "earthworks_upR"], ["earthworks_upBL", "earthworks_upBR"]] select _bank) select (_right >= 0)
            };
        };
        if (_d < _best) then { _best = _d; _ent = _x; _name = _want };
    };
} forEach (all3DENEntities#0);
if (isNull _ent) then { [["Earthworks: drop it on the edge of a trench section", "Earthworks: drop it on a trench section"] select (_kind in ["net", "bridge"]), 1] call BIS_fnc_3DENNotification };
earthworks_edenJob = [_e, _ent, _name];
collect3DENHistory {
    earthworks_edenJob params ["_e", "_ent", "_name"];
    delete3DENEntities [_e];
    if (!isNull _ent) then { _ent set3DENAttribute [_name, true]; set3DENSelected [_ent] };
};
