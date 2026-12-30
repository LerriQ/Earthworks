/*
 * earthworks_fnc_nearFob - nearest friendly FOB radio that covers a position, or objNull
 * Params: [position, side]
 */
params ["_pos", "_side"];
private _best = objNull; private _bd = earthworks_set_fobRadius;
{
    if (!isNull _x && {_x getVariable ["earthworks_side", sideUnknown] == _side}) then {
        private _d = _x distance2D _pos;
        if (_d <= _bd) then { _best = _x; _bd = _d };
    };
} forEach (missionNamespace getVariable ["earthworks_fobs", []]);
_best
