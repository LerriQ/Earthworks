/*
 * earthworks_fnc_saveOwn  (server) - our own save beside the one of Antistasi, for versions that do not ask other mods
 * It lies where Antistasi keeps this campaign: in the profile of the mission, or in the one of the server (old campaigns)
 * Params: [campaign ID]                         -> takes it out ("" = the running campaign)
 *         [campaign ID, server ID]              -> reads it. Returns: data of earthworks_fnc_savePack or []
 *         [campaign ID, server ID, data]        -> writes it, [] = nothing to keep
 */
params ["_id", "_server", "_data"];
private _read = !isNil "_server" && {isNil "_data"};
if (_id == "" && {isNil "_server"}) then { _id = (missionNamespace getVariable ["A3A_saveTarget", [false, ""]])#1 };
if (isNil "_server") then { _server = (missionNamespace getVariable ["A3A_saveTarget", [false, ""]])#0 };
if (isNil "_data") then { _data = [] };
private _space = [profileNamespace, missionProfileNamespace] select (_server isEqualType false);
private _all = _space getVariable ["earthworks_campaigns", []];        // [[campaign ID, map, data], ...]
if !(_all isEqualType []) then { _all = [] };
private _i = _all findIf { (_x#0) == _id && {(_x#1) == worldName} };
if (_read) exitWith { if (_i < 0) then { [] } else { +(_all#_i#2) } };
if (_i < 0 && {_data isEqualTo []}) exitWith { [] };
// campaigns that were deleted in Antistasi do not need theirs any more
private _known = [];
{ { if (_x isEqualType [] && {(_x param [0, 0]) isEqualType ""}) then { _known pushBack (_x#0) } } forEach (_space getVariable [_x, []]) } forEach ["antistasiSavedGames", "antistasiUltimate2SavedGames"];
_all = _all select { (_x#0) != _id && {_known isEqualTo [] || {(_x#0) in _known}} };
if (_data isNotEqualTo []) then { _all pushBack [_id, worldName, _data] };
_space setVariable ["earthworks_campaigns", _all];
if (_server isEqualType false) then { saveMissionProfileNamespace } else { saveProfileNamespace };
_data
