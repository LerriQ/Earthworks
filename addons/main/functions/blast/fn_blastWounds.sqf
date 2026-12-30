/*
 * earthworks_fnc_blastWounds - wound handler for ACE medical (see addon earthworks_ace)
 * Params: [unit, [[damage, body part, real damage], ...], type of damage, ammo class]
 * Returns: the same with less damage, or [] = no wound at all
 */
if (earthworks_blastLog isEqualTo []) exitWith { _this };
params ["_unit", "_damages", "_type", ["_ammo", ""]];
private _thrown = _type in ["collision", "falling"];     // a covered man is not hurt by the push of the blast either
private _seat = _type == "vehiclehit";          // blast on somebody in a vehicle, ACE does not say from what
if (_seat) then { _ammo = "" };
if (_seat && {!((objectParent _unit) isKindOf "StaticWeapon")}) exitWith { _this };
if (!_seat && !_thrown && {_ammo call earthworks_fnc_blastReach == 0}) exitWith { _this };
private _part = [_unit, _ammo, _thrown] call earthworks_fnc_blastFactor;
if (_part >= 1) exitWith { _this };
if (_part <= 0) exitWith { [] };
private _out = +_this;
if (!_thrown && {_ammo call earthworks_fnc_blastReach < 0}) then {
    // fragments can only hit what sticks out
    private _seen = [["head"], ["head", "body", "leftarm", "rightarm"]] select (_part > 0.5);
    _damages = _damages select { toLowerANSI (_x#1) in _seen };
};
if (_damages isEqualTo []) exitWith { [] };
// only his head sticks out: a serious wound, not certain death
_out set [1, _damages apply { private _d = +_x; private _k = _part * (1 min (2.4 / ((_x#0) max 0.01))); _d set [0, (_x#0) * _k]; if (count _x > 2) then { _d set [2, (_x#2) * _k] }; _d }];
_out