/*
 * earthworks_fnc_groundFree - a painted picture is not needed any more
 * The game does not give back the memory of such a texture when its display is closed: it is kept and used again.
 * Params: [display, pixels, really close it?]
 */
params ["_name", ["_px", 0], ["_close", false]];
if (_name == "") exitWith {};
private _d = findDisplay _name;
if (!_close && {!isNull _d}) exitWith {
    { ctrlDelete _x } forEach allControls _d;
    _d setVariable ["earthworks_painted", nil];
    (earthworks_groundPool getOrDefault [_px, [], true]) pushBack _name;
};
_d closeDisplay 1;
private _open = uiNamespace getVariable ["earthworks_groundOpen", []];
_open deleteAt (_open find _name);
