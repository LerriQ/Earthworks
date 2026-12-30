/* earthworks_fnc_groundName - the texture that shows a display. Params: [entry of earthworks_groundAll] */
params ["_e"];
format ["#(rgb,%1,%1,1)ui(""earthworks_groundTex"",""%2"",""co"")", _e#7, _e#0]
