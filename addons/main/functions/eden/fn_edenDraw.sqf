/*
 * earthworks_fnc_edenDraw  (editor, every frame) - nodes where a trench can go on, why something cannot be built, and where
 * tunnels run: from above they cannot be seen
 */
if (!is3DEN || {isNil "earthworks_edenMoving"}) exitWith {};
{
    private _why = _x getVariable ["earthworks_why", ""];
    if (_why != "") then { drawIcon3D ["\a3\ui_f\data\map\markers\military\warning_ca.paa", [1, 0.35, 0.2, 1], ASLToAGL ((getPosWorld _x) vectorAdd [0, 0, 1.2]), 1, 1, 0, _why, 2, 0.04, "RobotoCondensedBold", "center"] };
} forEach ((earthworks_preHave select { (_x#3) != "" }) apply { _x#0 });
if (earthworks_nodes isEqualTo []) exitWith {};
earthworks_edenMoving params [["_ent", objNull], ["_snap", []], ["_lines", []]];
// (in sunlight bright colours turn white, as in earthworks_fnc_draw3D)
private _green = [[0.3, 1, 0.35, 1], [0, 0.3, 0.01, 1]] select earthworks_daylight;
private _blue = [[0.35, 0.8, 1, 1], [0, 0.1, 0.55, 1]] select earthworks_daylight;
{ drawLine3D [ASLToAGL (_x#0), ASLToAGL (_x#1), _green, 10] } forEach _lines;
private _cam = getPosASL get3DENCamera;
private _earth = [[1, 0.72, 0.2, 0.8], [0.45, 0.2, 0, 1]] select earthworks_daylight;
{
    private _root = _x#2;
    if (!isNull _root && {_root distance2D _cam < 250}) then {
        private _def = earthworks_defs get (_root getVariable "earthworks_def");
        if ((earthworks_pieces get (_def get "piece")) get "tunnel") then {
            private _lines = _root getVariable "earthworks_outline";
            if (isNil "_lines") then {
                (_root getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
                _lines = [_def, _pos, _dir, _up, sideUnknown] call earthworks_fnc_outline;
                _root setVariable ["earthworks_outline", _lines];
            };
            { drawLine3D [ASLToAGL (_x#0), ASLToAGL (_x#1), _earth, 5] } forEach _lines;
        };
    };
} forEach earthworks_preHave;
// near the mouse, or around the trench that is selected
private _m = screenToWorld getMousePosition;
if (_cam distance2D _m > 400) exitWith {};
{
    private _node = _x;
    if (!isNull _node && {_node distance2D _m < 14}) then {
        (_node getVariable "earthworks_node") params ["_np", "_base"];
        private _free = [_node] call earthworks_fnc_nodeFree;
        if (_free isNotEqualTo []) then {
            private _at = [_np#0, _np#1, (_np#2) + 0.35];
            drawIcon3D ["\a3\ui_f\data\map\groupicons\selector_selectable_ca.paa", _blue, ASLToAGL _at, 0.9, 0.9, 0];
            {
                private _h = _base + 30 * _x;
                drawLine3D [ASLToAGL [(_np#0) + 0.45 * sin _h, (_np#1) + 0.45 * cos _h, _at#2], ASLToAGL [(_np#0) + 1.3 * sin _h, (_np#1) + 1.3 * cos _h, _at#2], _blue, 8];
            } forEach _free;
        };
    };
} forEach earthworks_nodes;