/* earthworks_fnc_edenAgain  (editor, menu Tools) - fills everything in and digs it again, should something ever look wrong */
earthworks_batch = [];
{ if (!isNull (_x#2)) then { [_x#2] call earthworks_fnc_srvRemove } } forEach earthworks_preHave;
call earthworks_fnc_batchEnd;
earthworks_preHave = [];
earthworks_edenUndo = "";
earthworks_edenDirty = true;