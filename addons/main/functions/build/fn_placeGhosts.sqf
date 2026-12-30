/*
 * earthworks_fnc_placeGhosts  (client) - previews for these trench models, those that are right already stay
 * Params: names of the pieces   Returns: the preview objects
 */
private _have = earthworks_pl get "ghosts";
private _new = [];
{
    private _old = _have param [_forEachIndex, []];
    if (_old isNotEqualTo [] && {(_old param [4, ""]) == _x}) then { _new pushBack _old } else {
        if (_old isNotEqualTo []) then { deleteVehicle (_old#0) };
        private _o = ((earthworks_pieces get _x) get "object") createVehicleLocal [0, 0, 0];
        _o enableSimulation false;
        player disableCollisionWith _o;
        _new pushBack [_o, [0, 0, 0], 0, 0, _x];
    };
} forEach _this;
{ deleteVehicle (_x#0) } forEach (_have select [count _this, 999]);
earthworks_pl set ["ghosts", _new];
_new apply { _x#0 }
