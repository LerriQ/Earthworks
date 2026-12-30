/* earthworks_fnc_hasTool - can this unit dig? */
params ["_unit"];
!earthworks_set_needTool
    || { !isClass (configFile >> "CfgWeapons" >> "ACE_EntrenchingTool") }
    || { "ACE_EntrenchingTool" in (items _unit) }
