/*
 * earthworks_fnc_startPlacement  (client) - shows the preview of a structure and takes over the mouse
 * Params: [definition id]
 */
params ["_id"];
private _def = earthworks_defs get _id;
if (isNil "_def" || earthworks_placing || earthworks_working) exitWith {};
private _side = side group player;
private _trench = (_def get "type") == "trench";
private _upgrade = (_def get "type") == "upgrade";      // hangs on a section: earthworks_fnc_upFrame
private _ghosts = [];
private _radius = 1.5;
if (_trench || _upgrade) then {
    _radius = 2;           // (their previews: earthworks_fnc_placeGhosts)
} else {
    {
        _x params ["_class", "_offset", "_pdir"];
        _class = [_class, _side] call earthworks_fnc_partClass;
        ([_class] call earthworks_fnc_classInfo) params ["_h", "_min", "_max"];
        private _o = _class createVehicleLocal [0, 0, 0];
        _o enableSimulation false;
        _o allowDamage false;
        if (_o isKindOf "AllVehicles") then { _o lock 2 };
        if (_o isKindOf "ReammoBox_F") then { clearWeaponCargo _o; clearMagazineCargo _o; clearItemCargo _o; clearBackpackCargo _o; _o lockInventory true };
        _ghosts pushBack [_o, _offset, _pdir, _h];
        _radius = _radius max ((vectorMagnitude [_offset#0, _offset#1, 0]) + 0.5 * (((_max#0) - (_min#0)) max ((_max#1) - (_min#1))));
    } forEach (_def get "parts");
    // bushes: [object, offset, heading, height of its middle, size]
    {
        private _made = [(getPosASL player) vectorAdd [0, 0, -300], _x#2] call earthworks_fnc_plant;
        _ghosts pushBack [_made#0, [_x#0, _x#1, 0], 47 * _forEachIndex, _made#2, _made#1];
    } forEach (_def get "plants");
};
{ player disableCollisionWith (_x#0) } forEach _ghosts;

earthworks_pl = createHashMapFromArray [
    ["def", _def], ["trench", _trench], ["upgrade", _upgrade], ["ghosts", _ghosts], ["radius", _radius],
    ["rot", 0], ["variant", 0], ["lift", 0], ["level", (_def get "align") == 0],
    ["pose", []], ["links", []], ["reason", "Aim at the ground"], ["checked", 0], ["outline", []], ["eh", []],
    ["flip", false], ["why", ""], ["way", 0], ["plan", []], ["count", 0], ["node", objNull], ["marks", []], ["seen", []]
];
earthworks_placing = true;

private _disp = findDisplay 46;
private _eh = [];
_eh pushBack ["MouseButtonDown", _disp displayAddEventHandler ["MouseButtonDown", { _this call earthworks_fnc_placeMouse }]];
_eh pushBack ["MouseZChanged", _disp displayAddEventHandler ["MouseZChanged", { _this call earthworks_fnc_placeWheel }]];
_eh pushBack ["KeyDown", _disp displayAddEventHandler ["KeyDown", { _this call earthworks_fnc_placeKey }]];
earthworks_pl set ["eh", _eh];
// keep the scroll menu closed and the weapon quiet while placing
{ inGameUISetEventHandler [_x, "true"] } forEach ["PrevAction", "NextAction", "Action"];
earthworks_pl set ["fire", player addAction ["", {}, nil, 0, false, true, "DefaultAction", "earthworks_placing"]];
earthworks_pl set ["unit", player];
"earthworks_help" cutRsc ["earthworks_help", "PLAIN", 0, false];
earthworks_pl set ["pfh", [{ call earthworks_fnc_placeFrame }, 0] call CBA_fnc_addPerFrameHandler];
