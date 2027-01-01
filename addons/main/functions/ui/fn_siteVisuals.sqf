/*
 * earthworks_fnc_siteVisuals  (client, 20x per second)
 * Shows unfinished structures as local objects that rise smoothly out of the ground.
 * earthworks_dummies: [[root, [[object, final position, up, height], ...], shown progress, time finished], ...]
 */
private _now = diag_tickTime;
if (earthworks_shovels isNotEqualTo []) then { call earthworks_fnc_digTick };
if (_now > earthworks_dummyScan) then {
    earthworks_dummyScan = _now + 0.4;
    call earthworks_fnc_props;
    private _have = earthworks_dummies apply { _x#0 };
    {
        if (!isNull _x && {!(_x getVariable ["earthworks_built", false])} && {_x distance2D positionCameraToWorld [0, 0, 0] < 300} && {!(_x in _have)}) then {
            private _root = _x;
            private _def = earthworks_defs get (_root getVariable ["earthworks_def", ""]);
            private _pose = _root getVariable ["earthworks_pose", []];
            if (isNil "_def" || {_pose isEqualTo []}) then { continue };
            _pose params ["_pos", "_dir", "_up"];
            private _basis = [_dir, _up] call earthworks_fnc_basis;
            private _list = [];
            if ((_def get "type") == "trench") then {
                private _piece = earthworks_pieces get (_def get "piece");       // (nobody sees a tunnel rise)
                if (isNull ((_root getVariable ["earthworks_parts", []]) param [0, objNull]) && {!(_piece get "tunnel") || {(_piece get "corridor") isNotEqualTo []}}) then {
                    private _o = ((earthworks_pieces get (_def get "piece")) get "object") createVehicleLocal [0, 0, 0];
                    _o setObjectTexture [0, surfaceTexture [_pos#0, _pos#1]];
                    _o setObjectTexture [1, [_pos] call earthworks_fnc_soilTexture];
                    _o setVectorDirAndUp [_basis#1, _up];
                    _list pushBack [_o, _pos, _up, ((0 boundingBoxReal _o)#1#2) + 0.04];
                };
            } else { if ((_def get "type") == "upgrade") then {
                (_root getVariable ["earthworks_upClass", ["", 0]]) params ["_class", "_turn"];
                if (_class == "") then { continue };
                private _o = _class createVehicleLocal [0, 0, 0];
                _o setVectorDirAndUp [([_dir + _turn, _up] call earthworks_fnc_basis)#1, _up];
                [_o, _class, _pos, false] call earthworks_fnc_upPaint;
                _list pushBack [_o, _pos, _up, if ("_net_vehicle" in _class) then { 3 } else { 1.1 }];
            } else {
                {
                    _x params ["_class", "_offset", "_pdir", "_mode"];
                    if (_mode == 0) then {
                        _class = [_class, _root getVariable "earthworks_side"] call earthworks_fnc_partClass;
                        ([_class] call earthworks_fnc_classInfo) params ["_h", "", "_max"];
                        private _o = _class createVehicleLocal [0, 0, 0];
                        _o setVectorDirAndUp [((_basis#1) vectorMultiply cos _pdir) vectorAdd ((_basis#0) vectorMultiply sin _pdir), _up];
                        if (_o isKindOf "AllVehicles") then { _o lock 2 };
                        if (_o isKindOf "ReammoBox_F") then {
                            clearWeaponCargo _o; clearMagazineCargo _o; clearItemCargo _o; clearBackpackCargo _o;
                            _o lockInventory true;
                        };
                        _list pushBack [_o, [_pos, _basis, _offset vectorAdd [0, 0, _h]] call earthworks_fnc_toWorld, _up, 0.88 * (_max#2 + _h)];
                    };
                } forEach (_def get "parts");
                { _list pushBack [_x#0, (_x#3) vectorAdd [0, 0, _x#2], _up, 1.6 * (_x#2)] } forEach ([_def, _pos, _dir, _up, _root] call earthworks_fnc_plantSite);
            } };
            {
                _x params ["_o", "_wp", "_u", "_h"];
                _o enableSimulation false;
                _o allowDamage false;
                _o setVariable ["earthworks_root", _root];
                _o setPosWorld (_wp vectorAdd (_u vectorMultiply -_h));
            } forEach _list;
            if (_list isNotEqualTo []) then { earthworks_dummies pushBack [_root, _list, -1, -1] };
            if (count earthworks_dummies - count _have >= 8) then { break };       // the rest with the next scan
        };
    } forEach earthworks_near;
};

earthworks_dummies = earthworks_dummies select {
    _x params ["_root", "_list", "_shown", "_since"];
    private _keep = !isNull _root;
    if (_keep) then {
        private _trench = (_root getVariable ["earthworks_links", -1]) isEqualType [];
        private _p = _root getVariable ["earthworks_progress", 0];
        private _goal = if (_trench) then { 1 min (_p / 0.2) } else { _p };
        private _real = (_root getVariable ["earthworks_parts", []]) param [0, objNull];
        // hand over to the real object once it has arrived here
        if (_real isNotEqualTo objNull) then {
            if (_since < 0) then { _x set [3, _now]; _since = _now };
            _goal = 1;
            if (_now - _since > 0.25) then { _keep = false };
        } else {
            _x set [3, -1];
        };
        if (_keep && {_goal != _shown}) then {
            _shown = if (_shown < 0 || {abs (_goal - _shown) < 0.004}) then { _goal } else { _shown + (_goal - _shown) * 0.12 };
            _x set [2, _shown];
            { (_x#0) setPosWorld ((_x#1) vectorAdd ((_x#2) vectorMultiply (-(_x#3) * (1 - _shown)))) } forEach _list;
        };
        if (_keep && {_root distance2D positionCameraToWorld [0, 0, 0] > 330}) then { _keep = false };
    };
    if (!_keep) then { { deleteVehicle (_x#0) } forEach _list };
    _keep
};
