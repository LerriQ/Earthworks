/* earthworks_fnc_srvSupply  (server) - moves supplies. Params: [mode, truck, fob, unit] */
params ["_mode", "_truck", "_fob", "_unit"];
if (!([_truck] call earthworks_fnc_isTruck) || {_unit distance2D _truck > 15}) exitWith {};
private _load = _truck getVariable ["earthworks_truck", earthworks_set_truck];
if (_mode == "load") exitWith {
    if ((nearestObjects [_truck, [], 35]) findIf { _x isKindOf "earthworks_supply_depot" || {_x getVariable ["earthworks_depot", false]} } < 0) exitWith {};
    _truck setVariable ["earthworks_truck", earthworks_set_truck, true];
    ["earthworks_notify", ["Truck loaded"], _unit] call CBA_fnc_targetEvent;
};
if (isNull _fob || {isNil { _fob getVariable "earthworks_supply" }} || {_fob distance2D _truck > 50}) exitWith {};
private _amount = _load min 500;
if (_amount <= 0) exitWith {};
_truck setVariable ["earthworks_truck", _load - _amount, true];
private _total = (_fob getVariable "earthworks_supply") + _amount;
_fob setVariable ["earthworks_supply", _total, true];
["earthworks_notify", [format ["+%1 supplies. FOB now has %2", round _amount, round _total]], _unit] call CBA_fnc_targetEvent;
