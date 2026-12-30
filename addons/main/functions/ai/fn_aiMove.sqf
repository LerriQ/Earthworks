/*
 * earthworks_fnc_aiMove  (where the unit is local) - a move order of our own, on the way to a post
 * It is remembered, so that earthworks_fnc_aiTrench does not take it for a new order that ends the post.
 * Params: [unit, position ASL]
 */
params ["_unit", "_pos"];
_unit setVariable ["earthworks_myMove", _pos];
_unit setVariable ["earthworks_there", nil];
_unit doMove ASLToAGL _pos;