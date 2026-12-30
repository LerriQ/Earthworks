/*
 * earthworks_fnc_placeWheel  (client) - scroll turns, Ctrl+scroll turns finely, Shift+scroll raises
 * At a trench node it steps through the free directions instead.
 */
params ["", "_amount"];
if (!earthworks_placing) exitWith {};
private _s = [-1, 1] select (_amount > 0);
if (cba_events_shift) exitWith {
    if !(earthworks_pl get "trench") then { earthworks_pl set ["lift", -0.6 max (1.5 min ((earthworks_pl get "lift") + 0.05 * _s))] };
};
if ((earthworks_pl get "links") isNotEqualTo []) exitWith {
    earthworks_pl set ["variant", (earthworks_pl get "variant") + _s];
    earthworks_pl set ["checked", 0];
};
earthworks_pl set ["rot", (earthworks_pl get "rot") + _s * ([15, 2.5] select cba_events_control)];
