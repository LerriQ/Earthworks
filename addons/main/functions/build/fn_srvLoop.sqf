/* earthworks_fnc_srvLoop  (server, every 5 s) - destroyed structures, trenches deleted by Zeus, HAB overrun check */
{
    private _root = _x;
    if (!isNull _root) then {
        private _layout = _root getVariable ["earthworks_layout", []];
        private _parts = _root getVariable ["earthworks_parts", []];
        private _gone = false;
        if (_layout isNotEqualTo [] && {_root getVariable ["earthworks_built", false]} && {isNil { _root getVariable "earthworks_saveWait" }}) then {        // (its gun comes in a moment, see earthworks_fnc_saveGuns)
            private _solid = _layout select { (_x#6) == 0 && {(_x#1) != "CBA_BuildingPos"} };        // (invisible, never destroyed)
            if (_solid isEqualTo []) then { _solid = _layout };
            if ((_root getVariable "earthworks_def") == "FobRadio") then { _solid = [_layout#0] };
            private _manned = _parts findIf { !isNull _x && {((crew _x) findIf { alive _x }) >= 0} } >= 0;
            if (!_manned && {_solid findIf { private _o = _parts select (_x#0); !isNull _o && {alive _o} } < 0}) exitWith {
                _gone = true;
                [_root, false] call earthworks_fnc_srvRemove;
            };
        };
        if (_root getVariable ["earthworks_open", false] && {isNull (_root getVariable ["earthworks_model", objNull])}) then {
            _gone = true;
            [_root] call earthworks_fnc_srvRemove;
        };
        if (!_gone && {_root getVariable ["earthworks_built", false]} && {!isNil { _root getVariable "earthworks_habActive" }}) then {
            private _side = _root getVariable "earthworks_side";
            private _foes = { alive _x && {side group _x != civilian} && {(side group _x) getFriend _side < 0.6} } count (_root nearEntities ["CAManBase", 30]);
            private _want = _foes < 2;
            if ((_root getVariable "earthworks_habActive") isNotEqualTo _want) then { [_root, _want] call earthworks_fnc_habToggle };
        };
    };
} forEach +earthworks_sites;
call earthworks_fnc_deployState;
// a hub or ramp that was deleted comes back as long as its sections are there
{ if (!isNull _x && {(([_x, "earthworks_cap", ["", []]] call earthworks_fnc_nodeGet)#0) != ""} && {isNull ((_x getVariable ["earthworks_capObj", [objNull, []]])#0)}) then { [_x] call earthworks_fnc_updateNode } } forEach +earthworks_nodes;
