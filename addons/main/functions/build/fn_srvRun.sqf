/*
 * earthworks_fnc_srvRun  (server) - everything one click placed. A zigzag line stops at the first section
 * that does not fit, the others would not be connected.
 * Params: [definition id, [[position ASL, heading, up, ends, another definition id or ""], ...], unit]
 */
params ["_id", "_list", "_unit"];
private _hadNodes = +earthworks_nodes; private _hadSites = +earthworks_sites;
{
    _x params ["_pos", "_dir", "_up", "_ends", ["_other", ""]];
    if (isNull ([[_other, _id] select (_other == ""), _pos, _dir, _up, _unit, _ends, _forEachIndex == 0, false] call earthworks_fnc_srvPlace)) exitWith {};
} forEach (_list select [0, 8]);
["earthworks_nodes", earthworks_nodes - _hadNodes] call earthworks_fnc_listSend;
["earthworks_sites", earthworks_sites - _hadSites] call earthworks_fnc_listSend;
