/*
 * earthworks_fnc_deploySigns - the Deployment Points a side may use
 * earthworks_deploySide on the object: "ANY" (default), "WEST", "EAST", "GUER" or "CIV". Params: [side]
 */
params ["_side"];
earthworks_signs = earthworks_signs select { !isNull _x };
earthworks_signs select { (_x getVariable ["earthworks_deploySide", "ANY"]) in ["ANY", str _side] }
