/*
 * earthworks_fnc_tileShapes - fills earthworks_tileNames and earthworks_tileFields, and works out every way to lay a tile of several squares into a block of 4 x 4 squares, the best ones first:
 * rows of four, rows of three, corners, rows of two. A tile less is a thing less that the game has to draw.
 * Returns: [[number of the shape (see earthworks_tileNames), squares [column + 4 * row, ...] with its origin first, reach], ...]
 *          reach = squares from its origin to its far end
 */
// models of ground tiles: square, triangle, several squares (tools/gen_models.py, SHAPES), and the squares they are made of, the first one is their origin
earthworks_tileNames = ["s", "t", "a", "b", "c", "d", "e", "f", "g", "h", "i", "j"];
earthworks_tileFields = [
    [[0, 0]], [[0, 0]], [[0, 0], [1, 0]], [[0, 0], [0, 1]], [[0, 0], [1, 0], [2, 0]], [[0, 0], [0, 1], [0, 2]],
    [[0, 0], [1, 0], [2, 0], [3, 0]], [[0, 0], [0, 1], [0, 2], [0, 3]],
    [[1, 0], [0, 1], [1, 1]], [[0, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [1, 1]], [[0, 0], [1, 0], [0, 1]]
];
private _out = [];
{
    _x params ["_code", "_fields"];
    for "_j" from 0 to 3 do {
        for "_i" from 0 to 3 do {
            private _at = _fields apply { [_i + _x#0, _j + _x#1] };
            if (_at findIf { (_x#0) > 3 || {(_x#1) > 3} } >= 0) then { continue };
            _out pushBack [_code, _at apply { (_x#0) + 4 * (_x#1) }, [1.5, 2.5, 3.5] select ((if (_code > 7) then { 2 } else { count _fields }) - 2)];
        };
    };
} forEach ([6, 7, 4, 5, 8, 9, 10, 11, 2, 3] apply { [_x, earthworks_tileFields#_x] });
_out
