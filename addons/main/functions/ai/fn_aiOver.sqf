/*
 * earthworks_fnc_aiOver  (where the unit is local) - somebody outside was sent to a place with a tunnel or a hideout below it
 * The ground there is made of tiles, the terrain lies up to 2.8 m deeper. The engine stops about 4 m before the place
 * and sometimes never is content: he walks about there for good (measured). So he is led the last metres.
 * With a waypoint as near as the engine gets is good enough: it counts as reached, the group goes on.
 * Params: [unit, his position ASL, where he was sent, by a waypoint?]   Returns: has he arrived at such a place?
 */
params ["_unit", "_p", "_dest", ["_wp", false]];
private _g = _dest call earthworks_fnc_origHeight;
if (_g - getTerrainHeightASL [_dest#0, _dest#1] < 2) exitWith { false };
private _d = _unit distance2D _dest;
if (_wp) exitWith { _d < 6 };
if (_d < 1.2) exitWith {
    // "ready", he stays here
    if (isPlayer leader _unit) then { _unit doMove getPosATL _unit } else { _unit setDestination [getPosATL _unit, "DoNotPlan", true] };
    true
};
if (_d < 9 && {!(_unit getVariable ["earthworks_aiLeading", false])} && {([_p, _dest, 20] call earthworks_fnc_aiAhead) < 0}) then {
    private _to = [_dest#0, _dest#1, _g];
    if ((lineIntersectsSurfaces [_p vectorAdd [0, 0, 1], _to vectorAdd [0, 0, 1], _unit, objNull, true, 4, "GEOM", "NONE"]) findIf {
        !isNull (_x#2) && {!((_x#2) isKindOf "CAManBase")} && {!((_x#2) isKindOf "earthworks_model_base")}
    } < 0) then { [_unit, [_to]] call earthworks_fnc_aiLead };
};
false
