/*
 * earthworks_fnc_blastInit  (every machine) - trenches protect against shells
 * The engine only checks one line from an explosion to a man, and fragments of ACE find gaps. So the
 * machine that owns an explosion near men in trenches notes where it was (earthworks_fnc_blastBoom) and tells
 * the machines that own those men. When the damage arrives, earthworks_fnc_blastFactor compares the place
 * with the corridors: no damage through earth, everything else stays as it is.
 * Damage is changed in one place only: with ACE medical in its wound handlers (addon earthworks_ace),
 * otherwise in a HandleDamage handler that men only have while they are near a trench.
 * Nothing listens while there are no trenches on the map.
 */
earthworks_blastEh = -1;             // mission event handler for new projectiles
earthworks_blastMen = [];            // local men with our HandleDamage handler
earthworks_blastVanilla = !isClass (configFile >> "CfgPatches" >> "ace_medical_engine");
earthworks_blastLambs = isClass (configFile >> "CfgPatches" >> "lambs_eventhandlers");
["earthworks_blast", { _this call earthworks_fnc_blastNote }] call CBA_fnc_addEventHandler;
[{
    private _on = earthworks_set_blast && {count earthworks_cells > 0};
    if (_on != (earthworks_blastEh >= 0)) then {
        if (_on) then {
            earthworks_blastEh = addMissionEventHandler ["ProjectileCreated", { call earthworks_fnc_blastWatch }];
            { [_x] call earthworks_fnc_blastWatch } forEach (8 allObjects 2);        // mines and shells that are there already
        } else {
            removeMissionEventHandler ["ProjectileCreated", earthworks_blastEh];
            earthworks_blastEh = -1;
        };
    };
    if (earthworks_blastLog isNotEqualTo []) then { earthworks_blastLog = earthworks_blastLog select { time - (_x#0) < 3 || {diag_frameNo - (_x#1) < 9} } };
    if (!earthworks_blastVanilla || {!_on && {earthworks_blastMen isEqualTo []}}) exitWith {};
    private _c = earthworks_cellSize;
    private _near = if (_on) then {
        allUnits select {
            local _x && {
                (getPosASL _x) params ["_px", "_py"];
                [floor (_px / _c), floor (_py / _c)] in earthworks_cells
            }
        }
    } else { [] };
    {
        if (!isNull _x) then {
            _x removeEventHandler ["HandleDamage", _x getVariable ["earthworks_blastEh", -1]];
            _x setVariable ["earthworks_blastEh", nil];
        };
    } forEach (earthworks_blastMen - _near);
    {
        // added late, so it comes after the handlers of missions and other mods
        _x setVariable ["earthworks_blastEh", _x addEventHandler ["HandleDamage", { call earthworks_fnc_blastDamage }]];
    } forEach (_near - earthworks_blastMen);
    earthworks_blastMen = _near;
}, 0.5] call CBA_fnc_addPerFrameHandler;