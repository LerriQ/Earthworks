/* earthworks_fnc_basis - [right, forward, up] unit vectors from a heading and an up vector */
params ["_dir", "_up"];
private _f = [sin _dir, cos _dir, 0];
_f set [2, -((_f#0) * (_up#0) + (_f#1) * (_up#1)) / ((_up#2) max 0.05)];
_f = vectorNormalized _f;
[vectorNormalized (_f vectorCrossProduct _up), _f, _up]
