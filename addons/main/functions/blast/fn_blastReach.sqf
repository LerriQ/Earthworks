/*
 * earthworks_fnc_blastReach
 * How far (m) an ammo class hurts when it explodes. 0 = does not explode, -1 = fragment of ACE.
 * Params: ammo class
 */
earthworks_blastAmmo getOrDefaultCall [_this, {
    private _cfg = configFile >> "CfgAmmo" >> _this;
    private _range = getNumber (_cfg >> "indirectHitRange");
    if (_this isKindOf ["ace_frag_base", configFile >> "CfgAmmo"]) then { -1 } else {
        if (getNumber (_cfg >> "explosive") > 0 && {_range > 0.3} && {getNumber (_cfg >> "indirectHit") > 0}) then {
            // damage falls to nothing at four times the range; fragments of ACE fly further
            (4 * _range) max ([0, 70] select (isClass (configFile >> "CfgPatches" >> "ace_frag")))
        } else { 0 }
    }
}, true]