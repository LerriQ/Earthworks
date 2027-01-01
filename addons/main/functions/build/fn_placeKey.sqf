/*
 * earthworks_fnc_placeKey  (client) - Escape cancels. F switches between level and slope, trench pieces
 * that are not the same on both sides are turned around. R takes another version (earthworks_fnc_placeVersion)
 */
params ["", "_key"];
if (!earthworks_placing) exitWith { false };
if (_key == 0x01) exitWith { call earthworks_fnc_placeEnd; true };
if (_key == 0x13 && {((earthworks_pl get "def") get "id") in earthworks_versions}) exitWith {       // R: other version
    // (not inside the event handler that goes away with it)
    [{ call earthworks_fnc_placeVersion }] call CBA_fnc_execNextFrame;
    true
};
if (_key == 0x21) exitWith {
    private _twin = (earthworks_pl get "def") get "mirror";
    if (_twin != "") exitWith {         // hideouts: the twin with the room on the other side
        private _def = earthworks_defs get _twin;
        earthworks_pl set ["def", _def];
        earthworks_pl set ["ghosts", (earthworks_pl get "ghosts") apply {
            deleteVehicle (_x#0);
            private _o = ((earthworks_pieces get (_def get "piece")) get "object") createVehicleLocal [0, 0, 0];
            _o enableSimulation false;
            player disableCollisionWith _o;
            [_o, [0, 0, 0], 0, 0]
        }];
        earthworks_pl set ["seen", []];
        earthworks_pl set ["checked", 0];
        true
    };
    private _what = ["level", "flip"] select (earthworks_pl get "trench" || {earthworks_pl get "upgrade"});
    earthworks_pl set [_what, !(earthworks_pl get _what)];
    earthworks_pl set ["checked", 0];
    true
};
false
