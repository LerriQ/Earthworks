/*
 * earthworks_fnc_workStart  (client)
 * Keeps digging until the job is done, the player moves off or presses the key again.
 * Params: [root, direction (1 build, -1 dismantle)]
 */
params ["_root", "_sign"];
if (isNull _root || earthworks_working || earthworks_placing) exitWith {};
earthworks_working = true;
[_root, _sign] spawn {
    params ["_root", "_sign"];
    private _unit = player;
    private _start = getPosASL _unit;
    private _def = earthworks_defs get (_root getVariable ["earthworks_def", ""]);
    private _title = format [["Dismantling: %1", "Building: %1"] select (_sign > 0), _def get "name"];
    private _wasBuilt = _root getVariable ["earthworks_built", false];
    if (_wasBuilt && _sign > 0) then { _title = format ["Repairing: %1", _def get "name"] };
    [_unit, true] call earthworks_fnc_workAnim;
    [_unit, true] call earthworks_fnc_strokeSend;
    if (earthworks_set_bar) then { "earthworks_hud" cutRsc ["earthworks_hud", "PLAIN", 0, false] };
    private _guess = 0; private _told = -1;
    private _keys = ["MoveForward", "MoveBack", "TurnLeft", "TurnRight", "MoveFastForward", "Fire", "DefaultAction"];
    sleep 0.35;
    private _begin = time;
    private _last = time;
    private _dug = false;
    private _finished = false;
    while { earthworks_working } do {
        sleep 0.05;
        if (isNull _root || {!alive _unit} || {lifeState _unit == "INCAPACITATED"} || {vehicle _unit != _unit} || {player != _unit}) exitWith {};
        if (_keys findIf { inputAction _x > 0 } >= 0 && {time - _begin > 0.1}) exitWith {};
        if (_unit distance2D _start > 1.5) exitWith {};
        private _p = _root getVariable ["earthworks_progress", 0];
        private _built = _root getVariable ["earthworks_built", false];
        // the server only tells every few percent: in between it counts on
        if (_p != _told) then { _told = _p; _guess = _p };
        _guess = (_p - 0.05) max (_guess min ((_p + 0.05) min 0.99));
        private _shown = [_guess, _p] select (_built || _p <= 0);
        if (_built && _sign > 0) then {
            private _parts = _root getVariable ["earthworks_parts", []];
            private _worst = 0;
            { _worst = _worst max (if (isNull _x || {!alive _x}) then { 1 } else { damage _x }) } forEach _parts;
            _shown = 1 - _worst;
        };
        if (earthworks_set_bar) then { [_title, _shown] call earthworks_fnc_hud };
        if (_sign > 0 && _built && {!_wasBuilt || {_shown > 0.98}}) exitWith { _finished = true };
        // moved, lay down or was knocked over
        if (_dug && {!(animationState _unit in ["earthworks_dig", "earthworks_ready"])}) exitWith {};
        // nothing gets done before the shovel is in the hands
        private _digs = [_unit, true] call earthworks_fnc_workAnim;
        if (_digs) then { _dug = animationState _unit == "earthworks_dig" } else { _last = time };
        if (_digs && {time - _last >= 1}) then {
            _last = time;
            ["earthworks_srvWork", [_root, _unit, _sign, 1, [_unit] call earthworks_fnc_isEngineer]] call CBA_fnc_serverEvent;
            [_unit] call earthworks_fnc_strokeSend;
            _guess = _guess + _sign * earthworks_set_speed * ([1, earthworks_set_engineer] select ([_unit] call earthworks_fnc_isEngineer)) / ((_def get "work") max 1);
        };
    };
    // keep going with the next unfinished piece in reach, e.g. along a trench
    if (_finished) then {
        sleep 0.35;
        private _next = earthworks_target;
        if (earthworks_working && {!isNull _next} && {_next != _root} && {!(_next getVariable ["earthworks_built", false])} && {_unit distance2D _start < 1.5}) exitWith {
            earthworks_working = false;
            [_next, 1] call earthworks_fnc_workStart;
        };
        _finished = false;
    };
    if (_finished) exitWith {};
    earthworks_working = false;
    "earthworks_hud" cutFadeOut 0.3;
    [_unit, false] call earthworks_fnc_workAnim;
};
