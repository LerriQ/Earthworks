/* earthworks_fnc_upFrame  (client, every frame while an upgrade is chosen) - shows it on the section the player looks at */
private _now = diag_tickTime;
if (_now < (earthworks_pl get "checked")) exitWith {};
earthworks_pl set ["checked", _now + 0.08];
private _unit = earthworks_pl get "unit"; private _def = earthworks_pl get "def";
([_unit, (earthworks_pl get "ghosts") apply { _x#0 }] call earthworks_fnc_upFind) params ["_host", "_side"];
switch (_def get "up") do {
    case "net": { _side = 0 };
    case "bridge": { _side = 2 };
    default { if (earthworks_pl get "flip") then { _side = -_side } };
};
private _who = side group _unit;
private _reason = [_def, _host, _side, _who] call earthworks_fnc_upCheck;
private _class = ""; private _turn = 0;
if (!isNull _host) then { ([_host, _def get "up", _side] call earthworks_fnc_upClass) params ["_c", "_t"]; _class = _c; _turn = _t };
if (_reason != "") then { _class = "" };
if ([_host, _side, _class] isNotEqualTo (earthworks_pl get "seen")) then {
    earthworks_pl set ["seen", [_host, _side, _class]];
    { deleteVehicle (_x#0) } forEach (earthworks_pl get "ghosts");
    earthworks_pl set ["ghosts", []];
    earthworks_pl set ["outline", []];
    if (_class != "") then {
        (_host getVariable "earthworks_pose") params ["_pos", "_dir", "_up"];
        private _o = _class createVehicleLocal [0, 0, 0];
        _o enableSimulation false; _o allowDamage false;
        player disableCollisionWith _o;
        _o setVectorDirAndUp [([_dir + _turn, _up] call earthworks_fnc_basis)#1, _up];
        _o setPosWorld _pos;
        [_o, _class, _pos, false] call earthworks_fnc_upPaint;
        earthworks_pl set ["ghosts", [[_o, [0, 0, 0], 0, 0]]];
        earthworks_pl set ["outline", [_def, _pos, _dir, _up, _who, [_class, _turn]] call earthworks_fnc_outline];
    };
};
if (!isNull _host) then { earthworks_pl set ["pose", _host getVariable "earthworks_pose"] };
earthworks_pl set ["plan", []];
earthworks_pl set ["up", [_host, _side]];
earthworks_pl set ["reason", _reason];
call earthworks_fnc_placeHelp;
