/*
 * earthworks_fnc_aiTrench  (every machine, 10x per second) - AI soldiers in and around trenches
 * The engine's path planner does not know trenches: soldiers inside would walk straight through the
 * wall into the hollow below the restored ground, soldiers outside never find a way in.
 * So inside a corridor the engine's own path following is switched off (PATH), orders stay untouched,
 * and earthworks_fnc_aiLead walks the soldier along the trench to where his order or his leader wants him.
 * Only soldiers that are local here and stand on dug ground are looked at.
 */
if (count earthworks_cells == 0 && {earthworks_aiHeld isEqualTo []}) exitWith {};
private _c = earthworks_cellSize;
private _t = time;
if (_t > earthworks_aiNext) then {
    earthworks_aiNext = _t + 1;
    // Dug ground in squares of 100 m, with those around them: most soldiers on a map are nowhere near a trench
    if (earthworks_zonesNew) then {
        earthworks_zonesNew = false; earthworks_zones = createHashMap;
        { private _i = floor ((_x#0) * _c / 100); private _j = floor ((_x#1) * _c / 100); for "_a" from -1 to 1 do { for "_b" from -1 to 1 do { earthworks_zones set [[_i + _a, _j + _b], true] } } } forEach keys earthworks_cells;
    };
    private _mine = []; private _posted = [];
    {
        if (local _x && {!isPlayer _x}) then {
            if (!isNil { _x getVariable "earthworks_post" }) then { _posted pushBack _x };
            if (!isNull assignedVehicle _x) then { _x call earthworks_fnc_aiSeat };       // (it has to know which seats are old)
            if (isNull objectParent _x) then { (getPosASL _x) params ["_px", "_py"]; if ([floor (_px / 100), floor (_py / 100)] in earthworks_zones) then { _mine pushBack _x } };
        };
    } forEach allUnits;
    earthworks_aiNear = _mine select {
        (getPosASL _x) params ["_px", "_py"];
        // a few metres around as well: the planner lets men who are sent into a hideout stop beside it
        [[0, 0], [6, 0], [-6, 0], [0, 6], [0, -6]] findIf { [floor ((_px + _x#0) / _c), floor ((_py + _x#1) / _c)] in earthworks_cells } >= 0 || {
            // ordered to a weapon in a trench: the engine does not even start to walk there
            private _veh = _x call earthworks_fnc_aiSeat;
            !isNull _veh && {_x distance2D _veh < 80} && {
                (getPosASL _veh) params ["_vx", "_vy"];
                [floor (_vx / _c), floor (_vy / _c)] in earthworks_cells
            }
        }
    };
    // whoever got away some other way (teleported, trench filled in) gets his feet back
    {
        if !(_x in earthworks_aiNear) then {
            if (!isNull _x && {local _x}) then { _x call earthworks_fnc_aiRelease };
            earthworks_aiHeld set [_forEachIndex, objNull];
        };
    } forEach earthworks_aiHeld;
    earthworks_aiHeld = earthworks_aiHeld - [objNull];
    { if !(_x in earthworks_aiNear) then { [_x] call earthworks_fnc_aiPostWalk } } forEach _posted;
    { [_x] call earthworks_fnc_aiGarrison } forEach _mine;
    { if (!(_x getVariable ["earthworks_aiHold", false]) && {isNull (_x getVariable ["bis_fnc_moduleRemoteControl_owner", objNull])}) then { _x call earthworks_fnc_aiStuck } } forEach _mine;
};

// Is a point (ASL or AGL, only x and y count) inside a corridor or a room? Above a tunnel people walk about like
// anywhere else: orders to go there mean the ground, except for somebody who (or whose leader) is below already
private _below = false;
private _inside = {
    private _cl = earthworks_cells getOrDefault [[floor (_this#0 / _c), floor (_this#1 / _c)], []];
    if (_cl isEqualTo []) exitWith { false };
    private _strips = _cl param [3, []];
    if (!_below && {_strips isNotEqualTo []}) then { _strips = _strips select { count _x < 8 } };
    ([_this#0, _this#1, (_cl#2) + _strips] call earthworks_fnc_corridorDist) < 0
};
{
    private _unit = _x;
    if (alive _unit && {isNull objectParent _unit} && {isNull attachedTo _unit}
        && {isNull (_unit getVariable ["bis_fnc_moduleRemoteControl_owner", objNull])}) then {
        private _p = getPosASL _unit;
        _p params ["_px", "_py", "_pz"];
        private _cell = earthworks_cells getOrDefault [[floor (_px / _c), floor (_py / _c)], [[], 0, [], []]];
        private _near = _cell#2;
        private _low = (_p call earthworks_fnc_origHeight) - _pz;
        private _in = false;
        if (_low > 0.3) then {
            if ((_cell param [3, []]) isNotEqualTo []) then { _near = _near + (_cell#3) };
            private _d = [_px, _py, _near] call earthworks_fnc_corridorDist;
            _in = _d < 0.4;            // with his back to the wall he stands a little inside it
            if (earthworks_aiLed findIf { (_x#0) == _unit } < 0) then { [_unit, _low, _cell#2] call earthworks_fnc_backOnFloor };
            if (!_in && {_low > 0.45}) then {
                // below the restored ground: up onto the bank in front of him
                private _v = velocity _unit;
                if (vectorMagnitude [_v#0, _v#1, 0] < 0.3) then { _v = vectorDir _unit };
                _v = vectorNormalized [_v#0, _v#1, 0];
                private _i = 0;
                while { _i < 5 && {([_px, _py, _near] call earthworks_fnc_corridorDist) < 0.6} } do {
                    _px = _px + 0.2 * (_v#0); _py = _py + 0.2 * (_v#1); _i = _i + 1;
                };
                private _g = [_px, _py] call earthworks_fnc_origHeight;
                private _hit = lineIntersectsSurfaces [[_px, _py, _g + 0.75], [_px, _py, _g - 0.35], _unit, objNull, true, 1, "ROADWAY", "NONE"];
                if (_hit isNotEqualTo []) then { _g = _hit#0#0#2 };
                _unit setPosASL [_px, _py, _g + 0.03];
                _unit setVelocity [0, 0, 0];
            };
        };
        private _led = earthworks_aiLed findIf { (_x#0) == _unit } >= 0;
        private _held = _unit getVariable ["earthworks_aiHold", false];
        if (!_led && {_unit getVariable ["earthworks_aiLeading", false]}) then {
            _unit enableAI "ANIM";              // came from another machine half way
            _unit setVariable ["earthworks_aiLeading", nil, true];
        };
        if (_in) then {
            if (_unit checkAIFeature "PATH") then {
                _unit disableAI "PATH";
                _unit setVariable ["earthworks_aiHold", true, true];
                _held = true;
            };
            if (_held) then { earthworks_aiHeld pushBackUnique _unit };      // (he may have come from another machine like this)
        } else {
            if (_held && !_led) then {
                _unit call earthworks_fnc_aiRelease;
                earthworks_aiHeld = earthworks_aiHeld - [_unit];
                _held = false;
            };
        };

        // An enemy in the same trench, or in his way to it: first he fights
        private _close = (_led || {_in && {_low > 0.6}}) && {[_unit, _p, _in, _led] call earthworks_fnc_aiClose};
        if (_close) then {
            if (_led) then { { if ((_x#0) == _unit) then { _x set [4, 0] } } forEach earthworks_aiLed };       // (earthworks_fnc_aiStep gives him his hands back)
            _unit setVariable ["earthworks_aiThink", _t + 0.5];
            if (_in && {!(toUpperANSI unitPos _unit in ["UP", "MIDDLE"])}) then { _unit setVariable ["earthworks_aiPosture", "UP", true]; _unit setUnitPosWeak "UP" };
            continue;
        };

        // told not to move by a mission or a garrison tool: he stays, but uses the edge of the trench
        if (_in && {!_held} && {_low > 0.6} && {_unit checkAIFeature "ANIM"}) then { [_unit, [], _low, ([_px, _py, _cell#2] call earthworks_fnc_corridorDist) < 0] call earthworks_fnc_aiFight };

        // Stands in the boards of the wall (the engine moved him before he was taken over, or somebody pushed him): a step
        // or two along the wall bring him out again
        if (_in && _held && {!_led} && {_t > (_unit getVariable ["earthworks_aiOut", 0])} && {_low > 0.6} && {_low < 2.2}) then {
            _unit setVariable ["earthworks_aiOut", _t + 1 + random 0.5];
            if (([_px, _py, _cell#2] call earthworks_fnc_corridorDist) > -0.2 && {abs speed _unit < 0.5} && {_unit checkAIFeature "ANIM"} && {_unit checkAIFeature "MOVE"}
                && {lifeState _unit in ["HEALTHY", "INJURED"]} && {!captive _unit} && {isNil { _unit getVariable "earthworks_post" }} && {isNull (_unit findNearestEnemy _unit)}) then {
                private _was = _unit getVariable ["earthworks_aiPlace", []];
                private _spot = [_unit, _p, 0.7, 3, 0] call earthworks_fnc_aiPlace;
                if (_spot isNotEqualTo []) then {
                    if (_was isNotEqualTo []) then { _spot set [2, _was#2] };
                    [_unit, [_spot#0], _spot#1] call earthworks_fnc_aiLead;
                    _led = earthworks_aiLed findIf { (_x#0) == _unit } >= 0;
                };
            };
        };

        // On his way already: he gets a new way while he walks when there is a new order, or when the man he
        // follows is somewhere else by now
        private _again = _led && {_in} && {_low > 0.6} && {_unit getVariable ["earthworks_aiAgain", false]
            || {(_unit getVariable ["earthworks_aiFor", []]) isNotEqualTo [] && {(_unit getVariable "earthworks_aiFor") distance2D leader _unit > 1.5}}};

        // where does he want to go? Soldiers told to stay put by a mission or by Zeus are left alone
        if ((!_led || _again) && {_held || {!_in}} && {_t > (_unit getVariable ["earthworks_aiThink", 0])}
            && {_led || {_unit checkAIFeature "ANIM"}} && {_unit checkAIFeature "MOVE"} && {_held || {_unit checkAIFeature "PATH"}}
            && {lifeState _unit in ["HEALTHY", "INJURED"]} && {!captive _unit}) then {
            _unit setVariable ["earthworks_aiThink", _t + 0.5 + random 0.3];
            _unit setVariable ["earthworks_aiFor", nil];
            (expectedDestination _unit) params ["_dest", "_mode"];
            private _leader = leader _unit;
            _below = (_in && {_low > 2.2}) || {private _lp = getPosASL _leader; (_lp call earthworks_fnc_origHeight) - (_lp#2) > 2.2};
            private _gap = 0;
            private _go = false;
            private _destIn = false;
            private _wp = [];
            private _face = -1;
            private _tight = 0.6;       // so close to his own place he has to be. (Afterwards a bit less: he slid on or turned round)
            private _there = {
                if (_led) exitWith {};
                if (_wp isNotEqualTo []) then { [_wp] call earthworks_fnc_aiWaypoint } else {
                    // the engine never notices that he is there: end the order, or he stays "busy" for good.
                    // Soldiers led by a player stay where he sent them
                    if (!isPlayer _leader) then { _unit doFollow _leader; _unit setVariable ["earthworks_aiThink", _t + 3] };
                };
            };
            // a soldier the mission maker put here holds his place until his group is sent somewhere else
            private _post = _unit getVariable ["earthworks_post", []];
            private _byPost = false;
            private _follow = objNull;      // walk behind this man, at the distance _gap
            if (_post isNotEqualTo []) then {
                private _g = group _unit; private _k = currentWaypoint _g;
                private _order = _k < count waypoints _g;       // (without orders it is equal, also when there never was one)
                // (LAMBS gives a garrison the order to hold the middle of the area: everybody has his place already)
                private _has = _order && {(_unit getVariable ["earthworks_garrison", 0]) != 2 || {waypointType [_g, _k] != "HOLD"}};
                // a waypoint near by: only the leader goes there and stays, so that the next one gets its turn
                _byPost = !(_has && {_unit == _leader});
                // "stay here" somewhere near the group changes nothing for the others, every other order does
                private _off = _has && {
                    private _at = waypointPosition [_g, _k];
                    if (waypointType [_g, _k] in ["HOLD", "SENTRY", "GUARD", "DISMISS", "SUPPORT", "TALK"]) then {
                        units _g findIf { (((_x getVariable ["earthworks_post", [[-1e5, 0, 0]]])#0) distance2D _at) < 20 } < 0
                    } else { ((_leader getVariable ["earthworks_post", _post])#0) distance2D _at > 5 }
                };
                // (when a waypoint is deleted, the engine still remembers the order to go there)
                if (_order) then { _g setVariable ["earthworks_lastWp", waypointPosition [_g, _k]] };
                private _alone = false;
                if (isPlayer _leader || {_off}
                    || {!(_has && {_unit == _leader}) && {_mode == "LEADER PLANNED"} && {!unitReady _unit} && {currentCommand _unit in ["", "MOVE"]}
                        && {_dest distance2D (_post#0) > 15} && {_dest distance2D (_g getVariable ["earthworks_lastWp", [-1e5, 0, 0]]) > 5}
                        && {_dest distance2D (_unit getVariable ["earthworks_myMove", [-1e5, 0, 0]]) > 5} && { _alone = _unit != _leader; true }}) then {
                    _byPost = false;
                    // (one man of a garrison who is sent off by himself: the others stay)
                    { [_x, false] call earthworks_fnc_aiPost } forEach ([units _g, [_unit]] select (_alone && {(_unit getVariable ["earthworks_garrison", 0]) > 0}));
                    _post = [];
                };
            };
            private _veh = _unit call earthworks_fnc_aiSeat;
            private _vehIn = !isNull _veh && {(getPosASL _veh) call _inside};
            if (!isNull _veh && {_in || _vehIn}) then {
                // ordered to a weapon or vehicle, and a trench is in the way: lead him there and let him get in
                _dest = getPosASL _veh; _destIn = _vehIn;
                if (_unit distance2D _veh < 3) then { [_unit, _veh] call earthworks_fnc_aiBoard } else { _go = true };
            } else { if (_mode == "LEADER PLANNED" && {!unitReady _unit} && {!_byPost}) then {
                _destIn = _dest call _inside;
                if (_unit == _leader && {currentWaypoint group _unit < count waypoints group _unit}) then {
                    // the engine may move waypoints out of trenches: take the place that was meant
                    _wp = [group _unit, currentWaypoint group _unit];
                    private _meant = waypointPosition _wp;
                    if (_meant distance2D _dest > 12) then { _wp = [] } else {
                        if (!_destIn && {_meant call _inside}) then { _dest = _meant; _destIn = true };
                    };
                };
                // several men sent to the same place: everybody gets one of his own beside it
                if (_destIn && {([_dest#0, _dest#1, (earthworks_cells getOrDefault [[floor (_dest#0 / _c), floor (_dest#1 / _c)], [[], 0, []]])#2] call earthworks_fnc_corridorDist) < 0}) then {
                    private _mine = _unit getVariable ["earthworks_aiPlace", []];
                    if (_mine isEqualTo [] || {(_mine#2) distance2D _dest > 1.5}) then {
                        _unit setVariable ["earthworks_aiPlace", nil];
                        _mine = [_unit, _dest, 0, 20, 0.05] call earthworks_fnc_aiPlace;
                        // in the middle of a crossing, and nobody else is there: exactly to that place
                        if (_mine isEqualTo [] || {(_mine#0) distance2D _dest > 2 && {allUnits findIf { _x != _unit && {alive _x} && {isNull objectParent _x} && {
                            private _his = _x getVariable ["earthworks_aiPlace", []];
                            (if (_his isEqualTo []) then { getPosASL _x } else { _his#0 }) distance2D _dest < 1.2
                        } } < 0}}) then { _mine = [_dest, -1, _dest] };
                        _unit setVariable ["earthworks_aiPlace", _mine];
                    };
                    _dest = _mine#0; _face = _mine#1;
                    _tight = [0.6, 1.1] select (_mine param [3, false]);
                };
                // in a trench he may stand on the firing step beside the place he was sent to
                if (_unit distance2D _dest > ([1.2, [1.7, _tight] select (_face >= 0)] select (_in && _destIn))) then { _go = _in || _destIn } else {
                    if (_in) then _there;
                    // he looks over the edge there, not at his leader (once: an order to look somewhere else stands)
                    if (_in && {!_led} && {_face >= 0} && {isNull (_unit findNearestEnemy _unit)}) then { [_unit, _face] call earthworks_fnc_aiWatch };
                };
                // on the ground above a tunnel the engine never gets quite there
                if (!_in && !_destIn && {[_unit, _p, _dest, _wp isNotEqualTo []] call earthworks_fnc_aiOver}) then _there;
            } else {
                if (_byPost) then {
                    // back to his post, but not in the middle of a fight
                    private _foe = _unit findNearestEnemy _unit;
                    private _busy = !isNull _foe && {_unit distance2D _foe < 500};
                    _dest = _post#0; _destIn = true;
                    // (or on the ground right above a post in a tunnel)
                    _go = _unit distance2D _dest > ([0.7, 3] select _busy) || {abs ((_dest#2) - _pz) > 1.5};
                    // he has arrived: the order that brought him here is done
                    if (!_go && {!(_unit getVariable ["earthworks_there", false])} && {currentCommand _unit != ""}) then { [_unit] call earthworks_fnc_aiThere };
                    if (!_go && {_busy isEqualTo (_unit getVariable ["earthworks_postLook", false])}) then {
                        _unit setVariable ["earthworks_postLook", !_busy];
                        _unit doWatch (if (_busy) then { objNull } else { ASLToAGL (_dest vectorAdd [60 * sin (_post#1), 60 * cos (_post#1), 1]) });
                    };
                };
                // men sent somewhere together by a player follow the first of them, not the player
                if (_post isEqualTo [] && {isPlayer _leader && {alive formationLeader _unit}}) then { _leader = formationLeader _unit };
                if (_post isEqualTo [] && {_unit != _leader} && {alive _leader} && {_mode != "LEADER PLANNED"} && {currentCommand _unit in ["", "MOVE"]}) then {
                    _dest = getPosASL _leader;
                    // Below the ground is what counts: in the corners of a crossing a leader stands a bit outside of all corridors, and
                    // his squad must not run for the way out because of that. Nor before he has been out for a second
                    _destIn = (_dest#2) < (_dest call earthworks_fnc_origHeight) - 0.3 && {
                        private _cl = earthworks_cells getOrDefault [[floor (_dest#0 / _c), floor (_dest#1 / _c)], []];
                        _cl isNotEqualTo [] && {([_dest#0, _dest#1, (_cl#2) + (_cl param [3, []])] call earthworks_fnc_corridorDist) < 0.8}
                    };
                    if (_destIn) then { _leader setVariable ["earthworks_aiIn", [_t, _dest]] } else {
                        (_leader getVariable ["earthworks_aiIn", [-10, _dest]]) params ["_when", "_where"];
                        if (_in && {_t - _when < 1.2}) then { _destIn = true; _dest = _where };
                    };
                    // in a fight without orders nobody leaves his place because the leader moves a bit
                    private _fight = combatBehaviour _unit == "COMBAT" && {count waypoints _unit < 2};
                    // his place in the row: whoever is nearer to the leader goes in front of him
                    private _mineFar = _unit distance2D _leader;
                    private _number = 1 + ({ _x != _unit && {_x != _leader} && {alive _x} && {!isPlayer _x} && {_x distance2D _leader < _mineFar} } count units _unit);
                    _gap = 2 * _number;
                    // into a hideout everybody comes along, as long as there are places
                    private _room = false;
                    if (_destIn && {([_dest#0, _dest#1, (earthworks_cells getOrDefault [[floor (_dest#0 / _c), floor (_dest#1 / _c)], [[], 0, []]])#2] call earthworks_fnc_corridorDist) > 0}) then {
                        private _spots = ([_dest] call earthworks_fnc_roomPlaces) apply { _x#0 };
                        private _n = (units _unit - [_leader]) find _unit;
                        _room = true;
                        if (_n < count _spots) then { _dest = _spots#_n; _gap = 0 };
                    };
                    private _far = _unit distance2D _dest;
                    // The leader is outside and on his way to somewhere else: come out at once. Whoever waits in
                    // the ramp until he is far enough away stands in his way, if his way leads back through it
                    private _leaving = !_destIn && !_fight && {local _leader} && {!isPlayer _leader} && {
                        (expectedDestination _leader) params ["_ld", "_lm"];
                        _lm == "LEADER PLANNED" && {!unitReady _leader} && {_ld distance2D _unit > 12}
                    };
                    _go = if (_destIn) then { !_in || {_far > _gap + (if (_gap == 0) then { 1 } else { if (_led) then { -99 } else { [0.8, 14] select _fight } })} } else { _in && {_leaving || {_far > ([12, 30] select _fight)}} };
                    // Around a leader who stands in the trench everybody has a place of his own on the firing steps. He
                    // keeps it until the leader has gone on; behind a leader who is walking they stay in a row
                    private _mine = _unit getVariable ["earthworks_aiPlace", []];
                    // (a leader who is on his way to somewhere far off is followed at once)
                    private _far2 = !_fight && {_leader getVariable ["earthworks_aiLeading", false]} && {(expectedDestination _leader) params ["_ld", "_lm"]; _lm == "LEADER PLANNED" && {_ld distance2D (_mine param [2, _ld]) > 7} && {(_mine param [2, _dest]) distance2D _dest > 1}};
                    if (_mine isNotEqualTo [] && {!_destIn || _room || _far2 || {(_mine#2) distance2D _dest > ([5.5, 14] select _fight)}}) then {
                        _mine = []; _unit setVariable ["earthworks_aiPlace", nil];
                    };
                    if (_destIn && !_room) then {
                        // (he has to stand for a moment first, or everybody jumps aside whenever he stops)
                        if (abs speed _leader > 2 || {_leader getVariable ["earthworks_aiLeading", false]}) then { _leader setVariable ["earthworks_aiWent", _t] };
                        private _rests = _t - (_leader getVariable ["earthworks_aiWent", -10]) > 2.5;
                        if (_mine isEqualTo [] && {_in} && !_rests) then { _follow = _leader };
                        if (_mine isEqualTo [] && {_rests || !_in}) then {
                            // (in a fight he looks for one where he is)
                            _mine = if (_fight && _in) then { [_unit, _p, 0, 12] call earthworks_fnc_aiPlace } else { [_unit, _dest, 1.6, 30] call earthworks_fnc_aiPlace };
                            if (_mine isNotEqualTo []) then { _mine set [2, _dest]; _unit setVariable ["earthworks_aiPlace", _mine] } else {
                                // the trench is full: he stays where he is, outside as well
                                _go = _in && {_far > 25};
                            };
                        };
                        if (_mine isNotEqualTo []) then {
                            private _foe = _unit findNearestEnemy _unit;
                            _dest = _mine#0; _face = _mine#1; _gap = 0;
                            _tight = [0.6, 1.1] select (_mine param [3, false]);
                            private _busy = !isNull _foe && {_unit distance2D _foe < 500};
                            _go = !_in || {_unit distance2D _dest > ([_tight, 3] select _busy)};
                            if (_in && !_led && !_go) then { [_unit, [_face, -1] select _busy] call earthworks_fnc_aiWatch };
                        };
                    };
                    _unit setVariable ["earthworks_aiFor", getPosASL _leader];
                };
            } };
            if (_go) then {
                private _way = [_p, _dest, _in, _destIn, if (isNull _follow) then { _gap } else { 0 }, _unit, !isNull _follow] call earthworks_fnc_aiRoute;
                // exactly to his post or his own place, not to the step next to it
                if (_post isNotEqualTo [] && {_dest isEqualTo (_post#0)}) then { _face = _post#1 };
                if (_face >= 0 && {_way isNotEqualTo []} && {(_way select -1) distance2D _dest < 2.4}) then { _way set [count _way - 1, _dest] };
                // as close as he can get, e.g. in front of the bed he was sent to
                if (_in && _destIn && {isNull _veh} && {_mode == "LEADER PLANNED"} && {_way isNotEqualTo []} && {(_way select -1) distance2D _unit < 0.6}) then _there else {
                    if (_way isNotEqualTo []) then { [_unit, _way, _face, _follow, _gap] call earthworks_fnc_aiLead };
                };
            } else {
                // under a roof there is no edge to shoot over
                if (_in && _held && !_led) then { [_unit, if (([_px, _py, _cell#2] call earthworks_fnc_corridorDist) > 0) then { [] } else { _cell#2 }, _low,
                    // Nobody lies down in an open trench: he would see nothing from there and never get up again. (The game does that
                    // to men who hear shots without knowing an enemy)
                    ([_px, _py, _cell#2] call earthworks_fnc_corridorDist) <= 0 && {_post isNotEqualTo [] || {!(combatBehaviour _unit in ["CARELESS", "SAFE"])}}] call earthworks_fnc_aiFight };
            };
            if (_led) then {
                // after a new order he need not go on
                if (!_go && {_unit getVariable ["earthworks_aiAgain", false]}) then { { if ((_x#0) == _unit) then { _x set [4, 0] } } forEach earthworks_aiLed };
                _unit setVariable ["earthworks_aiAgain", nil];
            };
        };
    };
} forEach earthworks_aiNear;
