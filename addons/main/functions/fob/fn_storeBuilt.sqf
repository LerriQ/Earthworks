/* earthworks_fnc_storeBuilt  (server) - ammunition as in earthworks_fnc_ammoBuilt, and a medical facility for ACE. Params: [root] */
params ["_root"];
[_root] call earthworks_fnc_ammoBuilt;
private _obj = (_root getVariable ["earthworks_parts", []]) param [0, objNull];
if (!isNull _obj) then { _obj setVariable ["ace_medical_isMedicalFacility", true, true] };
