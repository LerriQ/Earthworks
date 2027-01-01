/*
 * earthworks_fnc_wheelFill  (client) - draws one ring of the wheel
 * Params: [display, category id or "" for the category ring]
 */
params ["_d", "_cat"];
{ ctrlDelete _x } forEach (_d getVariable ["earthworks_ctrls", []]);
earthworks_wheelCat = _cat;
private _items = [];        // [label, picture, info title, info text, problem, action data, preview]
private _side = side group player;
private _fob = [getPosWorld player, _side] call earthworks_fnc_nearFob;
if (_cat == "") then {
    {
        _x params ["_id", "_name", "_icon", "_desc", "_list"];
        if (earthworks_whoSet && {(_list findIf { [player, _x] call earthworks_fnc_mayBuild }) < 0}) then { continue };
        _items pushBack [_name, format ["z\earthworks\addons\main\data\icons\%1_ca.paa", _icon], _name, _desc, "", ["cat", _id], ""];
    } forEach earthworks_cats;
} else {
    private _entry = earthworks_cats select (earthworks_cats findIf { (_x#0) == _cat });
    private _ids = +(_entry#5);          // [name, [ids], [versions]]
    // without FOBs a radio is good for nothing
    if (earthworks_set_simple) then { _ids = _ids select { ((earthworks_defs get (_x#1#0)) get "onBuilt") != "earthworks_fnc_fobBuilt" } };
    if (earthworks_whoSet) then {        // settings: only what this player may build
        _ids = (_ids apply {
            _x params ["_label", "_same", "_names"];
            private _may = []; { if ([player, _x] call earthworks_fnc_mayBuild) then { _may pushBack _forEachIndex } } forEach _same;
            [_label, _may apply { _same#_x }, _may apply { _names#_x }]
        }) select { (_x#1) isNotEqualTo [] };
    };
    private _all = count _ids;
    private _page = _d getVariable "earthworks_page";
    private _max = 10;
    if (count _ids > _max) then {
        private _pages = ceil (count _ids / 9);
        _page = _page mod _pages;
        _ids = _ids select [_page * 9, 9];
    };
    {
        _x params ["_label", "_same", "_names"];
        private _count = count _same;
        private _ver = 0 max (_same find (earthworks_wheelVer getOrDefault [(earthworks_versions getOrDefault [_same#0, ["", _same]])#1#0, ""]));
        private _thing = _same#_ver;
        private _def = earthworks_defs get _thing;
        private _problem = [_def, getPosWorld player, _side] call earthworks_fnc_checkRules;
        private _pic = "";
        if ((_def get "type") == "trench") then {
            _pic = format ["z\earthworks\addons\main\data\icons\trench_%1_ca.paa", [_def get "icon", _def get "piece"] select ((_def get "icon") == "")];
        } else {
            private _parts = _def get "parts";
            private _show = _parts findIf { (_x#3) == 1 };
            private _cls = [(_parts select (_show max 0))#0, _side] call earthworks_fnc_partClass;
            _pic = getText (configFile >> "CfgVehicles" >> _cls >> "editorPreview");
            // layouts of many parts have a picture of their own
            private _own = format ["z\earthworks\addons\main\data\buildables\%1.jpg", _thing];
            if (fileExists _own) then { _pic = _own };
            if (_pic == "" || {!fileExists _pic}) then { _pic = format ["z\earthworks\addons\main\data\icons\%1_ca.paa", _entry#2] };
        };
        private _info = _def get "desc";
        private _facts = [];
        if (!earthworks_set_simple && !earthworks_set_infinite) then { _facts pushBack (["Free", format ["Cost %1", _def get "cost"]] select ((_def get "cost") > 0)) };
        private _secs = (_def get "work") / earthworks_set_speed / ([1, earthworks_set_engineer] select ([player] call earthworks_fnc_isEngineer));
        _facts pushBack format ["%1 s for you", ceil _secs];
        if (!earthworks_set_simple) then {
            ([_def, _fob] call earthworks_fnc_limit) params ["_limit", "_have"];
            if (_limit > 0) then { _facts pushBack (if (isNull _fob) then { format ["Max %1 %2per FOB", _limit, _def get "kinName"] } else { format ["%1 of %2 %3here", _have, _limit, _def get "kinName"] }) };
        };
        private _title = _def get "name";
        _info = _info + "<br/><t color='#f0c060'>" + (_facts joinString "   ") + "</t>";
        if (_count > 1) then {
            _title = format ["%1: %2", _label, _names#_ver];
            _info = _info + format ["<br/><t color='#a8d0ff'>Scroll: version %1 of %2</t>", _ver + 1, _count];
            _label = format ["%1<br/><t size='%3' color='#a8d0ff'>%2 versions</t>", _label, _count, 0.55 max (0.85 min (7 / (3 max (12 min (count _ids)))))];
        } else { _label = _title };
        _items pushBack [_label, _pic, _title, _info, _problem, ["item", _thing, _same], _pic];
    } forEach _ids;
    if (_all > _max) then {
        _items pushBack ["More...", format ["z\earthworks\addons\main\data\icons\%1_ca.paa", _entry#2], "More", "Next page", "", ["page"], ""];
    };
};
private _n = count _items;
private _px = pixelW; private _py = pixelH;
private _size = 0.80 * safeZoneH / _py;             // wheel diameter in pixels
private _cx = safeZoneX + safeZoneW / 2; private _cy = safeZoneY + safeZoneH / 2;
private _ctrls = []; private _wedges = [];
private _rect = { params ["_c", "_x", "_y", "_w", "_h"]; _c ctrlSetPosition [_cx + (_x - _w / 2) * _px, _cy + (_y - _h / 2) * _py, _w * _px, _h * _py]; _c ctrlCommit 0 };
private _wn = 2 max (12 min _n);
for "_i" from 0 to (_n - 1) do {
    private _w = _d ctrlCreate ["earthworks_picture", -1];
    _w ctrlSetText format ["z\earthworks\addons\main\data\wheel\wedge%1_ca.paa", _wn];
    [_w, 0, 0, _size, _size] call _rect;
    _w ctrlSetAngle [_i * 360 / _wn, 0.5, 0.5];
    _ctrls pushBack _w; _wedges pushBack _w;
};
private _disc = _d ctrlCreate ["earthworks_picture", -1];
_disc ctrlSetText "z\earthworks\addons\main\data\wheel\disc_ca.paa";
_disc ctrlSetTextColor [0.05, 0.055, 0.05, 0.9];
[_disc, 0, 0, _size, _size] call _rect;
_ctrls pushBack _disc;
{
    _x params ["_label", "_pic", "", "", "_problem"];
    private _a = _forEachIndex * 360 / _wn;
    private _r = _size * 0.375;
    private _iw = _size * (0.135 min (1.35 / (_wn max 6)));
    private _p = _d ctrlCreate ["earthworks_pictureAspect", -1];
    _p ctrlSetText _pic;
    [_p, _r * sin _a, -_r * cos _a - _size * 0.018, _iw, _iw * 0.72] call _rect;
    private _t = _d ctrlCreate ["earthworks_text", -1];
    _t ctrlSetStructuredText parseText format ["<t align='center' shadow='2' size='%3' color='%2'>%1</t>", _label, ["#ffffff", "#ff9070"] select (_problem != ""), 0.62 max (0.95 min (8 / _wn))];
    [_t, _r * sin _a, -_r * cos _a + _size * 0.058, _size * 0.17, _size * 0.055] call _rect;
    if (_problem != "") then { _p ctrlSetTextColor [1, 1, 1, 0.45] };
    _ctrls append [_p, _t];
} forEach _items;
private _pre = _d ctrlCreate ["earthworks_pictureAspect", -1];
[_pre, 0, -_size * 0.075, _size * 0.25, _size * 0.14] call _rect;
private _info = _d ctrlCreate ["earthworks_text", -1];
[_info, 0, _size * 0.085, _size * 0.36, _size * 0.19] call _rect;
_ctrls append [_pre, _info];
_d setVariable ["earthworks_items", _items];
_d setVariable ["earthworks_hover", -2];
_d setVariable ["earthworks_geom", [_cx, _cy, _size]];
_d setVariable ["earthworks_ctrls", _ctrls];
_d setVariable ["earthworks_wedges", _wedges];
_d setVariable ["earthworks_center", [_pre, _info]];
private _status = if (earthworks_set_simple) then { "Simple building: everything is free and works anywhere" } else {
    if (isNull _fob) then { "No FOB here. Trenches always work; place a FOB Radio (Support) for the rest." }
    else { format ["FOB supplies: %1", if (earthworks_set_infinite) then { "unlimited" } else { round (_fob getVariable ["earthworks_supply", 0]) }] }
};
(_d displayCtrl 10) ctrlSetStructuredText parseText format ["<t align='center' shadow='2'>%1<br/><t size='0.8' color='#c0c0c0'>LMB: select   |   RMB: %2   |   1-9: quick select%3</t></t>", _status, ["back", "close"] select (_cat == ""), ["", "   |   Scroll: other version"] select (_items findIf { count ((_x#5) param [2, []]) > 1 } >= 0)];
[_d] call earthworks_fnc_wheelFrame;
