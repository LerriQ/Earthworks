/*
 * earthworks_fnc_spaceCheck  (client) - is there room for a structure? Returns "" or the reason
 * Params: [definition, origin ASL, basis, side, ignored objects, wall it is joined to]
 */
params ["_def", "_pos", "_basis", "_side", "_ignore", "_joined"];
if ((_def get "parts") findIf { !("CamoNet" in str (_x#0) || {(_x#0) isEqualTo "earthworks_bush"}) } < 0) exitWith { "" };       // nets go over things, bushes anywhere
private _friends = if (isNull _joined) then { [] } else { _joined getVariable ["earthworks_parts", []] };
private _reason = "";
{
    _x params ["_class", "_offset", "_pdir"];
    _class = [_class, _side] call earthworks_fnc_partClass;
    if ("CamoNet" in str (_x#0) || {_class == "CBA_BuildingPos"}) then { continue };
    ([_class] call earthworks_fnc_classInfo) params ["_h", "_min", "_max"];
    private _f = ((_basis#1) vectorMultiply cos _pdir) vectorAdd ((_basis#0) vectorMultiply sin _pdir);
    private _pb = [_f vectorCrossProduct (_basis#2), _f, _basis#2];
    private _o = [_pos, _basis, _offset] call earthworks_fnc_toWorld;
    private _top = (_max#2) + _h;
    private _sx = 0.82; private _x0 = (_min#0) * _sx; private _x1 = (_max#0) * _sx;
    private _y0 = (_min#1) * _sx; private _y1 = (_max#1) * _sx;
    if (_class isKindOf ["StaticWeapon", configFile >> "CfgVehicles"]) then {
        // the bounding box of a tripod weapon reaches far above and around it
        _top = _top min 1.5; _x0 = -0.6; _x1 = 0.6; _y0 = -1; _y1 = 0.9;
    };
    private _z0 = 0.35 min (_top * 0.4); private _z1 = _top * 0.8;
    {
        _x params ["_a", "_b"];
        private _hits = lineIntersectsSurfaces [[_o, _pb, _a] call earthworks_fnc_toWorld, [_o, _pb, _b] call earthworks_fnc_toWorld, objNull, objNull, true, 8, "GEOM", "NONE"];
        {
            private _hit = _x#2;
            if (!isNull _hit && {!(_hit in _ignore)} && {!(_hit in _friends)}
                && {isNull _joined || {!((_hit getVariable ["earthworks_root", objNull]) isEqualTo _joined)}} && {!(_hit isKindOf "earthworks_model_base")}
                && {!(isSimpleObject _hit && {"earthworks" in toLowerANSI ((getModelInfo _hit)#1)})}) exitWith {
                _reason = ["Something is in the way", "Someone is in the way"] select (_hit isKindOf "CAManBase");
            };
        } forEach _hits;
        if (_reason != "") exitWith {};
    } forEach [
        [[_x0, _y0, _z0], [_x1, _y1, _z1]], [[_x1, _y0, _z0], [_x0, _y1, _z1]],
        [[_x0, 0, _z0], [_x1, 0, _z0]], [[0, _y0, _z0], [0, _y1, _z0]], [[0, 0, _z1], [0, 0, _z0]]
    ];
    if (_reason != "") exitWith {};
} forEach (_def get "parts");
_reason
