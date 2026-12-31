/*
 * earthworks_fnc_putDown - puts an object in its place, turned the way it belongs
 * For every patch of ground the game notes how high the things there reach, and it does so when something comes there, not when it
 * is turned. Tilted on the spot, whatever is higher than the object was when it stood level lets feet and bullets through, for example the upper end
 * of a trench on a slope. So: up, turn, down again, all in the same moment. Params: [object, position world, forward, up]
 */
params ["_o", "_pos", "_fwd", "_up"];
_o setPosWorld (_pos vectorAdd [0, 0, 40]);
_o setVectorDirAndUp [_fwd, _up];
_o setPosWorld _pos;
