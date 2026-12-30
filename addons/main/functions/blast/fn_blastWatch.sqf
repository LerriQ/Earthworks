/*
 * earthworks_fnc_blastWatch - a projectile was created: listen to it if it can explode
 * Params: [projectile]
 */
params ["_shot"];
if ((typeOf _shot) call earthworks_fnc_blastReach > 0) then {
    _shot addEventHandler ["Explode", { call earthworks_fnc_blastBoom }];
};