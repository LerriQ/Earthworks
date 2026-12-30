/*
 * earthworks_fnc_manSystems - finished trenches near a place. Sections joined by nodes belong together
 * Params: [position, radius]   Returns: [[section, ...], ...], the nearest system first
 */
params ["_at", "_radius"];
private _left = earthworks_sites select { !isNull _x && {_x getVariable ["earthworks_built", false]} && {(_x getVariable ["earthworks_links", -1]) isEqualType []} };
private _out = [];
while { _left isNotEqualTo [] } do {
    private _all = [_left deleteAt 0];
    private _i = 0;
    while { _i < count _all } do {
        {
            if (!isNull _x) then { {
                private _k = if (isNull _x) then { -1 } else { _left find _x };
                if (_k >= 0) then { _all pushBack (_left deleteAt _k) };
            } forEach ([_x, "earthworks_arms", []] call earthworks_fnc_nodeGet) };
        } forEach ((_all#_i) getVariable "earthworks_links");
        _i = _i + 1;
    };
    private _d = selectMin (_all apply { _x distance2D _at });
    if (_d <= _radius) then { _out pushBack [_d, count _out, _all] };
};
_out sort true;
_out apply { _x#2 }