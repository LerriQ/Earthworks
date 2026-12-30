/*
 * earthworks_fnc_blastNote - remember an explosion for the damage that comes from it
 * The damage follows a frame later, when the blast may have thrown the men already: so their places
 * are noted as well.
 * Params: [ammo class, position ASL, men near a trench, only a harmless copy of the real one]
 */
params ["_ammo", "_pos", "_men", ["_copy", false]];
private _poses = createHashMap;
{
    if (local _x) then {
        private _pose = _x call earthworks_fnc_blastPose;
        _poses set [hashValue _x, _pose];
        // LAMBS lets soldiers dive three metres away from an explosion, in a trench that means out onto the
        // bank. It skips men who have done so a moment ago
        if (earthworks_blastLambs && {!isPlayer _x} && {((_pose#0) call earthworks_fnc_origHeight) - (_pose#0#2) > 0.5}) then {
            _x setVariable ["lambs_eventhandlers_explosionReactionTime", time + 5];
        };
    };
} forEach _men;
if (count _poses == 0) exitWith {};
earthworks_blastLog pushBack [time, diag_frameNo, _ammo, _pos, _copy, _poses, createHashMap];
if (count earthworks_blastLog > 60) then { earthworks_blastLog deleteAt 0 };