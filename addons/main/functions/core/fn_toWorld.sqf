/* earthworks_fnc_toWorld - model offset to world. Params: [origin, [right, forward, up], offset] */
params ["_o", "_b", "_v"];
_o vectorAdd ((_b#0) vectorMultiply (_v#0)) vectorAdd ((_b#1) vectorMultiply (_v#1)) vectorAdd ((_b#2) vectorMultiply (_v#2))
