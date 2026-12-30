/*
 * earthworks_fnc_deployParty - who travels together: a player, and the AI soldiers of his group within 15 m if he leads them
 * (or if no player does). Params: [unit]   Returns: [unit, others...]
 */
params ["_unit"];
private _party = [_unit];
if (earthworks_set_deployAI && {isPlayer _unit} && {leader _unit == _unit || {!isPlayer leader _unit}}) then {
    _party append (units _unit select { _x != _unit && {!isPlayer _x} && {_x distance _unit < 15} && {([_x] call earthworks_fnc_deployCan) == ""} });
};
_party
