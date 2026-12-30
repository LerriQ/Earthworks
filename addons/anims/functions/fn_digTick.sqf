/*
 * earthworks_fnc_digTick  (client, 20x per second while somebody digs nearby)
 * Everything that belongs to the digging animation: the shovel is in the hands exactly as long as the animation runs,
 * and sound and dirt come at the moments the blade goes in, the earth leaves it and lands.
 * earthworks_shovels: [[unit, local shovel, visible until, phase of the animation at the last look, shown from], ...]
 */
private _now = diag_tickTime;
private _cfg = configFile >> "CfgEarthworksShovel";
if (isNil "earthworks_shovelCfg") then {
    earthworks_shovelCfg = [getArray (_cfg >> "offset"), getText (_cfg >> "bone"), [getArray (_cfg >> "dir"), getArray (_cfg >> "up")],
        getNumber (_cfg >> "plant"), getNumber (_cfg >> "toss"), getNumber (_cfg >> "land"),
        getArray (_cfg >> "plantPos"), getArray (_cfg >> "tossPos"), getArray (_cfg >> "landPos")];
    // The blade: the digging sounds of Gruppe Adler Trenches if that mod is loaded (played from there, they are not part
    // of Earthworks), otherwise steps on gravel from the game. The falling earth is a recording of the game as well.
    private _foot = "a3\sounds_f\characters\footsteps\";
    earthworks_digSounds = [
        [[1, 2, 3, 4, 5, 6, 7, 8] apply { format ["%1gravel\gravel_run_%2.wss", _foot, _x] }, 1.1, 0.84],
        [[1, 2, 3, 4, 5, 6, 7, 8, 9, 10] apply { format ["%1_additionals\debris\dirt_debris_%2.wss", _foot, _x] }, 2.2, 0.9]
    ];
    if (fileExists "x\grad_trenches\addons\sounds\dig1.ogg") then {
        earthworks_digSounds set [0, [[1, 2, 3, 4, 5, 6, 7] apply { format ["x\grad_trenches\addons\sounds\dig%1.ogg", _x] }, 1, 1]];
    };
};
earthworks_shovelCfg params ["_offset", "_bone", "_pose", "_plant", "_toss", "_land", "_plantPos", "_tossPos", "_landPos"];
earthworks_shovels = earthworks_shovels select {
    _x params ["_unit", "_shovel", "_until", "_last"];
    private _keep = !isNull _unit && {alive _unit} && {_now < _until};
    private _move = animationState _unit;
    // an unconscious body keeps the name of its last move
    if (_keep && {_move in ["earthworks_dig", "earthworks_ready"]} && {lifeState _unit != "INCAPACITATED"}) then {
        if (isNull _shovel) then {
            _shovel = createSimpleObject ["Land_Shovel_F", [0, 0, 0], true];
            _shovel hideObject true;
            _shovel attachTo [_unit, _offset, _bone, true];
            _shovel setVectorDirAndUp _pose;
            _x set [1, _shovel];
            _x set [4, _now + 0.25];
        };
        if (_move == "earthworks_ready") exitWith {};
        // it takes the game a moment to bring a new attached object into its place in the hand
        if (isObjectHidden _shovel && {_now > _x#4}) then { _shovel hideObject false };
        private _phase = (getUnitMovesInfo _unit)#0;
        _x set [3, _phase];
        if (_last < 0 || {_phase == _last} || {_unit distance positionCameraToWorld [0, 0, 0] > 70}) exitWith {};
        private _span = (_phase - _last + 1) % 1;
        private _passed = { ((_this - _last + 1) % 1) <= _span && {_this != _last} };
        // clods of earth: position and speed relative to the unit
        private _clods = {
            params ["_n", "_at", "_v", "_spread", "_size", "_life"];
            private _p = _unit modelToWorldVisual _at;
            for "_i" from 1 to _n do {
                drop [["\A3\data_f\ParticleEffects\Universal\Mud.p3d", 1, 0, 1], "", "SpaceObject", 1, _life * (0.8 + random 0.4), _p,
                    _unit vectorModelToWorldVisual [(_v#0) + (random 2 - 1) * _spread, (_v#1) + (random 2 - 1) * _spread, (_v#2) + random _spread],
                    random 3, 12, 1, 0.02, [_size * (0.6 + random 0.8), _size * 0.8], [[1, 1, 1, 1], [1, 1, 1, 0.9]], [1], 0, 0, "", "", "",
                    random 360, false, 0.1];
            };
        };
        private _sound = {
            params ["_which", "_at"];
            (earthworks_digSounds select _which) params ["_files", "_volume", "_pitch"];
            playSound3D [selectRandom _files, objNull, false, AGLToASL (_unit modelToWorldVisual _at), _volume, _pitch * (0.95 + random 0.1), 60, 0, true];
        };
        if (_plant call _passed) then {
            [0, _plantPos] call _sound;
            [4, _plantPos, [0, 0, 0.7], 0.5, 0.05, 0.4] call _clods;
        };
        if (_toss call _passed) then {
            [9, _tossPos, [-1.9, 0.1, 0.5], 0.35, 0.11, 0.75] call _clods;
        };
        if (_land call _passed) then {
            [1, _landPos] call _sound;
            drop [["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 8, 0], "", "Billboard", 1, 1.6, _unit modelToWorldVisual _landPos,
                [0, 0, 0.25], random 1, 1.275, 1, 0.1, [0.35, 0.9], [[0.42, 0.34, 0.25, 0.22], [0.42, 0.34, 0.25, 0]], [1], 0, 0, "", "", ""];
        };
    } else {
        if (!isNull _shovel) then { deleteVehicle _shovel };
        _x set [3, -1];
    };
    _keep
};
