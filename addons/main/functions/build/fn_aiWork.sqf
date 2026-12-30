/* earthworks_fnc_aiWork  (scheduled, where the AI is local) - one AI builds until nothing is left */
params ["_unit", "_run"];
private _go = { earthworks_aiBusy && {_run == earthworks_aiRun} && {local _unit} };
private _leader = leader _unit;
private _skip = [];
// if he goes to another machine half way (his player leaves), earthworks_fnc_aiRepair cleans up there
_unit setVariable ["earthworks_aiWorkRun", _run];
_unit setVariable ["earthworks_aiWorker", true, true];
// otherwise workers drop prone and crawl to the site after the first distant shot
_unit disableAI "AUTOCOMBAT";
_unit disableAI "SUPPRESSION";
_unit setUnitPos "UP";
if (behaviour _unit == "COMBAT") then { _unit setCombatBehaviour "AWARE" };
while { call _go && {alive _unit} && {vehicle _unit == _unit} } do {
    private _side = side group _unit;
    private _open = earthworks_sites select {
        !isNull _x && {!(_x in _skip)} && {!(_x getVariable ["earthworks_built", false])}
        && {_x getVariable ["earthworks_side", sideUnknown] == _side} && {_x distance2D _leader < 200}
    };
    if (_open isEqualTo []) exitWith {};
    _open = _open apply { [_x distance2D _unit, netId _x, _x] };
    _open sort true;
    private _site = _open#0#2;
    private _r = _site getVariable ["earthworks_radius", 2];
    // (all at once, or two of them choose the same place)
    private _spot = [];
    isNil { _spot = [_site, _unit, (units group _unit) find _unit] call earthworks_fnc_workSpot };
    _unit doMove _spot;
    private _t = time + 20 + (_unit distance2D _spot) / 1.5;
    private _asked = time;
    private _still = getPosASL _unit; private _stillT = time;
    waitUntil {
        sleep 0.5;
        // told again only when he does not go: every order makes him stop and think
        private _led = _unit getVariable ["earthworks_aiLeading", false];
        if (time - _asked > 4 && {!_led} && {time - _stillT > 1.5} && {_unit distance2D _spot > 1.5}) then { _asked = time; _unit doMove _spot };
        if (_unit distance2D _still > 0.7) then { _still = getPosASL _unit; _stillT = time };
        if (time - _stillT > 9 && {!_led} && {lifeState _unit != "INCAPACITATED"}) then {
            // wedged between earth and walls: one step towards the goal, on top of whatever is there
            private _n = _unit getPos [1.5 min (_unit distance2D _spot), _unit getDir _spot];
            private _top = [_n#0, _n#1, (_n call earthworks_fnc_origHeight) + 0.1];
            private _hit = (lineIntersectsSurfaces [_top vectorAdd [0, 0, 1.2], _top vectorAdd [0, 0, -1.6], _unit, objNull, true, 4, "ROADWAY", "GEOM"]) select { !("ClutterCutter" in typeOf (_x#2)) };
            if (_hit isNotEqualTo []) then { _top = (_hit#0#0) vectorAdd [0, 0, 0.05] };
            _unit setPosASL _top;
            _stillT = time;
        };
        // near enough, but not where somebody else is digging: then on to his own place
        // (whoever is still being led through a trench would only stop where that way ends, like everybody else)
        !(call _go) || {!alive _unit} || {isNull _site} || {time > _t} || {!_led && {_unit distance2D _site < _r + 2.5} && {
            _unit distance2D _spot < 1 || {((_unit nearEntities ["CAManBase", 1.4]) findIf { _x != _unit && {alive _x} }) < 0}
        }}
    };
    if (!(call _go) || {!alive _unit}) exitWith {};
    if (isNull _site || {_unit distance2D _site > _r + 3.5}) then {
        _skip pushBack _site;
    } else {
        doStop _unit;
        _unit doWatch _site;
        sleep 0.5;
        _unit disableAI "ANIM";
        while { call _go && {alive _unit} && {!isNull _site} && {!(_site getVariable ["earthworks_built", false])} && {lifeState _unit != "INCAPACITATED"} } do {
            if ([_unit, true] call earthworks_fnc_workAnim) then {
                ["earthworks_srvWork", [_site, _unit, 1, 1, [_unit] call earthworks_fnc_isEngineer]] call CBA_fnc_serverEvent;
                [_unit] call earthworks_fnc_strokeSend;
            };
            sleep 1;
        };
        if (local _unit) then {
            [_unit, false] call earthworks_fnc_workAnim;
            _unit enableAI "ANIM";
        };
    };
};
if ((_unit getVariable ["earthworks_aiWorkRun", _run]) != _run) exitWith {};       // a newer order has him already
if (local _unit && {alive _unit}) then { _unit call earthworks_fnc_aiWorkEnd } else { _unit setVariable ["earthworks_aiWorkRun", nil] };
