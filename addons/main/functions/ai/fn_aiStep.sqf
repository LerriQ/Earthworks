/*
 * earthworks_fnc_aiStep  (every frame while somebody is on his way, see earthworks_fnc_aiLead)
 * Steers and paces all soldiers that are being led on this machine.
 */
params ["", "_handle"];
private _dt = 0 max ((time - earthworks_aiLedT) min 0.1);
earthworks_aiLedT = time;
if (_dt == 0) exitWith {};
private _speeds = [0, 1.5, 3.0, 3.9, 5.0];
private _frame = diag_frameNo; private _dtAll = _dt;
{
    _x params ["_unit", "_way", "_s", "", "_until"];
    // Every frame only near a player, otherwise about 12 times a second: nobody sees whether he turns softly
    if (time > (_s getOrDefault ["seenT", 0])) then { private _at = _unit; _s set ["seenT", time + 1 + random 0.5]; _s set ["seen", allPlayers findIf { _x distance2D _at < 300 } >= 0 || {!isNull curatorCamera && {curatorCamera distance2D _at < 300}}] };
    if (!(_s get "seen") && {time < (_s getOrDefault ["stepAt", 0])} && {time < _until}) then { continue };
    _dt = if (_s get "seen") then { _dtAll } else { 0.12 min (time - (_s getOrDefault ["stepWas", time - _dtAll])) };
    _s set ["stepAt", time + 0.08]; _s set ["stepWas", time];
    private _stop = !alive _unit || {!local _unit} || {!isNull objectParent _unit} || {time > _until} || {!(lifeState _unit in ["HEALTHY", "INJURED"])}
        || {isPlayer _unit} || {!isNull (_unit getVariable ["bis_fnc_moduleRemoteControl_owner", objNull])};      // taken over by somebody
    if (!_stop && {time > (_s get "orders")}) then {
        _s set ["orders", time + 0.5];
        // a new order: earthworks_fnc_aiTrench gives him a new way while he walks on. When it does not, he stops
        (expectedDestination _unit) params ["_d", "_m"];
        if (_m == "LEADER PLANNED" && {!unitReady _unit} && {_m != (_s get "mode") || {_d distance2D (_s get "dest") > 2}}) then {
            if (_unit getVariable ["earthworks_aiAgain", false]) then { _stop = true } else { _unit setVariable ["earthworks_aiAgain", true]; _unit setVariable ["earthworks_aiThink", 0] };
        };
    };
    private _there = _s get "there";
    if (!_stop) then {
        private _p = getPosASL _unit;
        // Whoever jumped in stays in free fall although he stands on the floor (measured: 16 m/s after a second),
        // because he never gets to play the landing: next to a hideout, where the terrain is deep, he goes through
        if ((velocity _unit)#2 < -3 && {!isTouchingGround _unit}) then {
            private _hit = [_p vectorAdd [0, 0, 0.5], 0.9, _unit] call earthworks_fnc_floorBelow;
            if (_hit isNotEqualTo []) then {
                _unit setVelocity [0, 0, 0];
                _p set [2, (_hit#0) + 0.02];
                _unit setPosASL _p;
            };
        };
        // where on the line is he?
        private _line = _s get "line"; private _k = _s get "k"; private _n = count _line - 1;
        private _d = _p distance2D (_line#_k#0);
        for "_i" from 1 to 8 do {
            if (_k >= _n) exitWith {};
            private _d1 = _p distance2D (_line#(_k + 1)#0);
            if (_d1 > _d && {_d1 > 0.25}) exitWith {};
            _k = _k + 1; _d = _d1;
        };
        // the next part of a long way
        if ((_s get "next") >= 0 && {_n - _k < 12}) then {
            ([[(_line#_n)#0] + (_way select [(_s get "next") - 1, 1e4])] call earthworks_fnc_aiPath) params ["_l", "_next"];
            _s set ["next", if (_next < 0) then { -1 } else { (_s get "next") - 1 + _next }];
            _line = (_line select [_k, 1e4]) + _l; _k = 0; _n = count _line - 1;
            _s set ["line", _line];
        };
        _s set ["k", _k];
        (_line#_k) params ["", "", "_left"];
        _left = _left + ([0, _d] select (_k == _n));
        private _pace = _s get "pace"; private _want = _s get "want";
        private _behind = _s get "behind";
        private _h0 = _s get "dir"; private _h = _h0;

        // the end of his way
        if (isNull _behind && !_there && {_k == _n}) then {
            private _b = _line#_n#0; private _a = _line#((_n - 1) max 0)#0;
            // after the order to stand he still goes 0.18 s at the speed he has (measured)
            if (_d < 0.05 + 0.18 * (abs speed _unit / 3.6) || {((_b#0) - (_a#0)) * ((_b#0) - (_p#0)) + ((_b#1) - (_a#1)) * ((_b#1) - (_p#1)) < 0}) then { _there = true } else {
                // somebody or a wall may keep him from the exact place: near enough, instead of going round it
                if (_d > 1.1) then { _s set ["near", -1] } else {
                    if ((_s get "near") < 0) then { _s set ["near", time] };
                    if (time - (_s get "near") > ([1.6, 0.8] select (_d < 0.6))) then { _there = true };
                };
            };
            _s set ["there", _there];
        };

        if (_there) then {
            // the last turn, on the spot
            private _face = _s get "face";
            if (_face < 0) then { _stop = true } else {
                // (only when he stands: he rolls on to where he looks, and that is the wall)
                _want = 0;
                if (abs speed _unit < 1.5) then { _h = _face };
                if (abs (((_face - _h0 + 540) mod 360) - 180) < 8) then { _stop = true };
            };
        } else {
            // a place ahead of him on the line, a bit to the right so that others can pass
            private _j = _n min (_k + ([2, 2, 3, 4, 5]#_pace));
            private _b = _line#_j#0; private _a = _line#((_j - 1) max 0)#0;
            private _tx = (_b#0) - (_a#0); private _ty = (_b#1) - (_a#1); private _tl = 0.01 max sqrt (_tx * _tx + _ty * _ty);
            private _side = _s get "side";
            private _fx = (_b#0) + _side * _ty / _tl - (_p#0); private _fy = (_b#1) - _side * _tx / _tl - (_p#1);
            private _fl = 0.01 max sqrt (_fx * _fx + _fy * _fy);
            _fx = _fx / _fl; _fy = _fy / _fl;
            if (_fl > 0.12) then { _h = _fx atan2 _fy };
            if (time > (_s get "look")) then {
                _s set ["look", time + 0.12 + random 0.04];
                private _sideTo = 0;
                // curves ahead (see earthworks_fnc_aiPath)
                private _r = 9;
                for "_i" from _k to (_n min (_k + 4)) do { _r = _r min (_line#_i#1) };
                _want = if (_r < 2.3) then { 1 } else { [2, 3] select (_r > 3.1) };
                if (isNull _behind) then {
                    if (_left < 2.3) then { _want = _want min ([2, 1] select (_left < 1.2)) };
                } else {
                    // keep the distance to the man he follows, who has gone on since this way was made
                    private _e = _left + (_behind distance2D (_s get "end")) * ([-1, 1] select ((_behind distance2D _p) > ((_s get "end") distance2D _p))) - (_s get "gap");
                    // his pace, evened out (where he was at the last look tells more than his velocity)
                    private _at2 = getPosASL _behind; private _then = _s getOrDefault ["his", [_at2, time - 0.12, 0.28 * abs speed _behind]];
                    private _his = (_then#2) + (((_at2 distance2D (_then#0)) / ((time - (_then#1)) max 0.05) min 6) - (_then#2)) * 0.2;
                    _s set ["his", [_at2, time, _his]];
                    // the pace that brings him to his distance softly, and rather the one he has than another one
                    private _v = 0 max (_his + 0.7 * _e);
                    if (_his < 0.5 && {_e < 0.6}) then { _v = 0 };
                    private _cost = 1e9; private _keep = 0;
                    { private _c = abs (_x - _v) - ([0, 0.55] select (_forEachIndex == _pace)) + ([0, 1.8] select (_forEachIndex == 4)); if (_c < _cost) then { _cost = _c; _keep = _forEachIndex } } forEach _speeds;
                    _want = if (_keep == 4 && {_want == 3}) then { 4 } else { _want min _keep };
                };                // he pushes against somebody: past him, as people do in a narrow lane
                if (_pace > 0 && {_p distance2D (_s get "at") < 0.06}) then {
                    if ((_s get "stuck") < 0) then { _s set ["stuck", time] } else {
                        if (time - (_s get "stuck") > 0.3) then {
                            private _men = ((ASLToAGL _p) nearEntities ["CAManBase", 1.3]) select { _x != _unit };
                            if (_men isNotEqualTo []) then {
                                private _ds = _men apply { (getPosASL _x) distance2D [(_p#0) + 0.4 * _fx, (_p#1) + 0.4 * _fy] };
                                private _man = _men#(_ds find selectMin _ds);
                                if (_man != (_s get "past")) then {
                                    if (!isNull (_s get "past")) then { _unit enableCollisionWith (_s get "past") };
                                    _unit disableCollisionWith _man;
                                    _s set ["past", _man];
                                };
                            };
                        };
                    };
                } else { _s set ["stuck", -1] };
                _s set ["at", _p];
                {
                    if (_x != _unit && {alive _x} && {abs ((getPosASL _x)#2 - (_p#2)) < 1.2}) then {
                        private _rel = (getPosASL _x) vectorDiff _p;
                        private _f = (_rel#0) * _fx + (_rel#1) * _fy;
                        private _q = (_rel#0) * _fy - (_rel#1) * _fx;         // to his right
                        private _far = sqrt (_f * _f + _q * _q);
                        // Two on the same spot who go the same way would stay inside each other: whoever set out later lets the
                        // other one go ahead. And whoever stands does not step in front of somebody who comes past
                        private _vel = velocity _x;
                        if (_far < 0.7 || {_pace == 0 && {_far < 3.4}}) then {
                            private _other = _x; private _k = earthworks_aiLed findIf { (_x#0) == _other };
                            private _fast = sqrt ((_vel#0) ^ 2 + (_vel#1) ^ 2);
                            if (_k >= 0 && {_fast > 0.8} && {time - (_s get "started") < 5}) then {
                                if (_pace == 0) then {
                                    private _soon = -((_rel#0) * (_vel#0) + (_rel#1) * (_vel#1)) / (_fast * _fast);      // seconds until he is nearest
                                    if (_soon > -0.15 && {_soon < 1.3} && {abs ((_rel#0) * (_vel#1) - (_rel#1) * (_vel#0)) / _fast < 1.1}) then { _want = 0 };
                                } else {
                                    if ((_vel#0) * _fx + (_vel#1) * _fy > 0.6 && {(((earthworks_aiLed#_k)#2) get "started") < (_s get "started")}) then { _want = 0 };
                                };
                            };
                        };
                        if (_f > 0 && {_f < 3.4} && {abs _q < 0.6}) then {
                            private _along = (_vel#0) * _fx + (_vel#1) * _fy;
                            if (_along > 0.6) then {        // same way: not faster than he is, and not into his back
                                private _i = _speeds findIf { _x > _along + 0.3 + (_f - 1) * 0.9 };
                                if (_i >= 0) then { _want = _want min ((_i - 1) max 1) };
                                if (_f < 0.8) then { _want = _want min 1; _s set ["change", 0] };
                            } else {
                                if (_along < -0.6) then { _sideTo = 0.35 } else { if (_f > 2.2) exitWith {};
                                    // he stands there. If he is about to go the same way he may go first, otherwise round him, where there is more room
                                    if (_pace == 0 && {time - (_s get "started") < 1.5} && {_x getVariable ["earthworks_aiLeading", false]} && {_f < 1.3}) then { _want = 0 } else {
                                        _want = _want min 2;
                                        private _c = earthworks_cellSize;
                                        {
                                            private _qx = (_p#0) + _f * _fx + _x * _fy; private _qy = (_p#1) + _f * _fy - _x * _fx;
                                            if (([_qx, _qy, (earthworks_cells getOrDefault [[floor (_qx / _c), floor (_qy / _c)], [[], 0, []]])#2] call earthworks_fnc_corridorDist) < -0.3) exitWith { _sideTo = _x };
                                        } forEach ([[_q - 0.7, _q + 0.7], [_q + 0.7, _q - 0.7]] select (_q < 0));
                                    };
                                };
                            };
                        };
                    };
                } forEach ((ASLToAGL _p) nearEntities ["CAManBase", 3.5]);
                // not into the boards
                if (_sideTo != 0) then {
                    private _qx = (_b#0) + _sideTo * _ty / _tl; private _qy = (_b#1) - _sideTo * _tx / _tl;
                    private _cl = earthworks_cells getOrDefault [[floor (_qx / earthworks_cellSize), floor (_qy / earthworks_cellSize)], [[], 0, []]];
                    if (([_qx, _qy, (_cl#2) + (_cl param [3, []])] call earthworks_fnc_corridorDist) > -0.32) then { _sideTo = 0 };
                };
                _s set ["sideTo", _sideTo];
                _s set ["want", _want];
            };
            private _sideTo = _s get "sideTo";
            if (_side != _sideTo) then { _s set ["side", _side + (((_sideTo - _side) max (-1.2 * _dt)) min (1.2 * _dt))] };
            // facing the other way he turns before he goes
            if (abs (((_h - _h0 + 540) mod 360) - 180) > ([50, 100] select (_pace > 0)) && {_want > 0}) then { _want = -1 };
        };
        if (!_stop) then {
            // turning: speeds up and slows down softly
            private _off = ((_h - _h0 + 540) mod 360) - 180;
            private _turning = _want < 0 || {_there};
            if (_want == 0 && !_turning) then { _off = 0 };
            // The engine works out where a man is only about ten times a second and draws what is between by itself. setDir throws
            // that away: he stands still and then jumps 0.4 m. setVectorDir does not, but only right after such a step, otherwise
            // he turns in one go. moveTime (not while one animation blends into the next) and his position show the steps
            private _sign = [moveTime _unit, _p];
            private _new = _sign isNotEqualTo (_s get "step");
            if (_new) then { _s set ["step", _sign]; _s set ["stepT", time] };
            private _still = time > (_s get "stepT") + 0.35;            // he stands quite still: nothing to be lost
            if (_new || _still) then {
                private _dt = if (_still) then { _dt } else { (time - (_s get "turnT")) min 0.12 };
                _s set ["turnT", time];
                private _most = [165, 210] select _turning;
                private _rate = _s get "rate";
                private _goal = ((_off * 6) max -_most) min _most;
                _rate = _rate + (((_goal - _rate) max (-1100 * _dt)) min (1100 * _dt));
                _s set ["rate", _rate];
                if (abs (_rate * _dt) > 0.02) then {
                    _h = _h0 + _rate * _dt;
                    _s set ["dir", _h];
                    if (_still) then { _unit setDir _h } else { _unit setVectorDir [sin _h, cos _h, 0] };
                };
            };
            // pace
            private _to = _want max 0;
            if (_to != _pace && {time > (_s get "change") || {_to == 0}}) then {
                // one step at a time, slower quickly, faster in peace
                if (_to > 0 && {_pace > 0}) then { _to = _pace + ([-1, 1] select (_to > _pace)) } else { _to = _to min 3 };
                _s set ["change", time + ([0.35, 0.9] select (_to > _pace))];
                _pace = _to; _s set ["pace", _pace];
            };
            private _gaits = _s get "gaits";
            private _anim = _gaits#_pace;
            if (_pace == 0 && {abs _off > 40} && {_turning}) then {
                private _t = _gaits#([5, 6] select (_off > 0));
                if (isClass (configFile >> "CfgMovesMaleSdr" >> "States" >> _t)) then { _anim = _t };
            };
            if (_pace == 0) then {
                // (he only has to stand still, however he does that)
                if ((_s get "anim") != _anim) then { if (speed _unit > 1 || {_anim != (_gaits#0)}) then { _unit playMoveNow _anim }; _s set ["anim", _anim] };
            } else {
                if (animationState _unit != _anim) then { _unit playMoveNow _anim };
                _s set ["anim", _anim];
            };
            // whoever follows somebody who does not go on is free again: he may look round, or take a place
            if (!isNull _behind && {_pace == 0} && {!_turning}) then {
                if ((_s get "idle") < 0) then { _s set ["idle", time] };
                if (time - (_s get "idle") > 0.7) then { _stop = true };
            } else { _s set ["idle", -1] };
        };
    };
    if (_stop) then {
        private _past = _s get "past";
        if (!isNull _past && {!isNull _unit}) then { _unit enableCollisionWith _past };
        private _mine = _unit getVariable ["earthworks_aiPlace", []];
        if (_there && {_mine isNotEqualTo []} && {_unit distance2D (_mine#0) < 1.1}) then { _mine set [3, true] };
        earthworks_aiLed set [_forEachIndex, []];
        if (!isNull _unit && {local _unit}) then {
            // Forget the path the engine planned before, or it puts him at the end of that one.
            // The order itself stays, he plans again from here. A leader who came out is sent on at
            // once, otherwise he first runs to the place he had in mind before the trench
            private _open = {
                params ["_px", "_py"];
                private _cl = earthworks_cells getOrDefault [[floor (_px / earthworks_cellSize), floor (_py / earthworks_cellSize)], [[], 0, []]];
                ([_px, _py, (_cl#2) + (_cl param [3, []])] call earthworks_fnc_corridorDist) > 0.3
            };
            (expectedDestination _unit) params ["_d", "_m"];
            // (to a place in a trench the engine finds no path, and would put him back where he started)
            if (_unit == leader _unit && {_m == "LEADER PLANNED"} && {(getPosASL _unit) call _open} && {_d call _open}) then {
                _unit setDestination [_d, _m, true];
            } else {
                _unit setDestination [getPosATL _unit, "DoNotPlan", true];
            };
            _unit enableAI "ANIM";
            _unit setVariable ["earthworks_aiLeading", nil, true];
            _unit setVariable ["earthworks_aiAgain", nil];
            _unit setVariable ["earthworks_aiThink", time + 0.3];
        };
    };
} forEach earthworks_aiLed;
earthworks_aiLed = earthworks_aiLed - [[]];
if (earthworks_aiLed isEqualTo []) then { [_handle] call CBA_fnc_removePerFrameHandler };
