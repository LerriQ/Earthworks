/* earthworks_fnc_saveSettings - the only addon option of this part, see earthworks_fnc_settings for the others */
["earthworks_set_antistasi", "CHECKBOX", ["Save buildings in Antistasi campaigns", "Everything that is built or begun is saved together with the campaign and is there again when it is loaded."],
    ["Earthworks", "Rules"], true, 1] call CBA_fnc_addSetting;
