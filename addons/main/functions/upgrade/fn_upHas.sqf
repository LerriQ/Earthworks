/*
 * earthworks_fnc_upHas - the upgrades of a trench section, planned and finished ones
 * Params: [section, side ("" = all, 0 = net, 1 = right, -1 = left)]   Returns: [site, ...]
 */
params ["_host", ["_side", ""]];
earthworks_sites select {
    !isNull _x && {
        (_x getVariable ["earthworks_on", [objNull, 0]]) params ["_h", "_s"];
        !isNull _h && {_h isEqualTo _host} && {_side isEqualTo "" || {_side isEqualTo _s}}
    }
}
