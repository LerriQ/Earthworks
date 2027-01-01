/*
 * earthworks_fnc_upPaint - gives an upgrade the colour of its place: nets green or sand, earth like the trench itself
 * Params: [object, class, position ASL, for everybody?]
 */
params ["_o", "_class", "_pos", "_all"];
private _what = if ("_net_" in _class) then { [0, [_pos] call earthworks_fnc_upColour] } else {
    if ("_bank_" in _class || {"_bridge_" in _class}) then { [1, [_pos] call earthworks_fnc_soilTexture] } else { [] }
};
if (_what isEqualTo []) exitWith {};
if (_all) then { _o setObjectTextureGlobal _what } else { _o setObjectTexture _what };
