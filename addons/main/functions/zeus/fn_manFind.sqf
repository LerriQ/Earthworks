/*
 * earthworks_fnc_manFind - AI soldiers on foot that could man a trench
 * Params: [position or [] , radius, sides, groups ([] = everybody within the radius)]
 */
params ["_at", "_radius", "_sides", ["_groups", []]];
private _all = if (_groups isNotEqualTo []) then { private _u = []; { _u append units _x } forEach _groups; _u } else {
    allUnits select { _x distance2D _at <= _radius && {side group _x in _sides} }
};
_all select {
    alive _x && {_x isKindOf "CAManBase"} && {isNull objectParent _x} && {isNull attachedTo _x} && {simulationEnabled _x}
        && {lifeState _x in ["HEALTHY", "INJURED"]} && {!captive _x} && {(units _x) findIf { isPlayer _x } < 0}
}