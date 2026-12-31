/* earthworks_fnc_zeusTick - gives the entry "Quick Move" of the right click menu its tick. Params: [action], see Zeus Enhanced */
params ["_action"];
private _on = (missionNamespace getVariable ["earthworks_zeusLast", [0, 5, false, 100, 1]])#2;
_action set [2, format ["\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_%1_ca.paa", ["unchecked", "checked"] select _on]];