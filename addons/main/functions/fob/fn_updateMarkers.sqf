/* earthworks_fnc_updateMarkers  (client) - map markers for friendly FOBs, HABs and hideouts to travel to */
private _side = side group player;
private _seen = [];
{
    private _root = _x;
    if (!isNull _root && {_root getVariable ["earthworks_side", sideUnknown] == _side}) then {
        private _fob = _root in (missionNamespace getVariable ["earthworks_fobs", []]);
        private _hab = _root getVariable "earthworks_habActive";
        if (_fob || {!isNil "_hab" && {_root getVariable ["earthworks_built", false]}}) then {
            private _m = "earthworks_" + (netId _root) + str (getPosWorld _root);
            _seen pushBack _m;
            if (markerShape _m == "") then {
                createMarkerLocal [_m, _root];
                _m setMarkerTypeLocal (["mil_triangle", "mil_flag"] select _fob);
                _m setMarkerSizeLocal [0.7, 0.7];
                _m setMarkerColorLocal ([_side, true] call BIS_fnc_sideColor);
            };
            private _text = if (_fob) then { if (earthworks_set_infinite || earthworks_set_simple) then { "FOB" } else { format ["FOB (%1)", round (_root getVariable ["earthworks_supply", 0])] } } else { ["HAB (blocked)", "HAB"] select _hab };
            _m setMarkerTextLocal _text;
        };
    };
} forEach earthworks_sites;
if (earthworks_set_deploy && {earthworks_signs isNotEqualTo []}) then {
    {
        private _m = "earthworks_go_" + (netId _x) + str (getPosWorld _x);
        _seen pushBack _m;
        if (markerShape _m == "") then {
            createMarkerLocal [_m, _x];
            _m setMarkerTypeLocal "mil_box";
            _m setMarkerSizeLocal [0.6, 0.6];
            _m setMarkerColorLocal ([_side, true] call BIS_fnc_sideColor);
        };
        _m setMarkerTextLocal (([_x] call earthworks_fnc_deployName) + (["", " (enemy near by)"] select (str _side in (_x getVariable ["earthworks_deployFoes", []]))));
    } forEach ([_side] call earthworks_fnc_deploySites);
};
{ if !(_x in _seen) then { deleteMarkerLocal _x } } forEach (missionNamespace getVariable ["earthworks_markers", []]);
earthworks_markers = _seen;
