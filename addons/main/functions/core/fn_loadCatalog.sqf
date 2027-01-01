/*
 * earthworks_fnc_loadCatalog
 * Reads CfgEarthworks once into hash maps: earthworks_defs (id -> definition) and
 * earthworks_cats (the segments of the build wheel, see below).
 */
private _cfg = configFile >> "CfgEarthworks";
earthworks_defs = createHashMap;
earthworks_cats = [];
{
    private _cat = configName _x;
    private _items = [];
    {
        if (getText (_x >> "category") == _cat && {getText (_x >> "name") != ""}) then {
            private _c = _x;
            private _def = createHashMapFromArray [["id", configName _x]];
            { _def set [_x, getText (_c >> _x)] } forEach ["name", "desc", "category", "type", "piece", "icon", "mirror", "up", "below", "kin", "kinName", "limitBy", "onBuilt", "onRemoved"];
            if ((_def get "kin") == "") then { _def set ["kin", _def get "id"] };
            if ((_def get "kinName") != "") then { _def set ["kinName", (_def get "kinName") + " "] };
            { _def set [_x, getNumber (_c >> _x)] } forEach ["cost", "work", "fob", "limit", "align", "snap", "maxSlope", "run", "fits", "link", "deploy"];
            _def set ["parts", getArray (_c >> "parts")];
            _def set ["plants", getArray (_c >> "plants")];
            _def set ["props", (getArray (_c >> "props")) select { isClass (configFile >> "CfgVehicles" >> _x#0) }];
            // leave out objects that do not exist in this game installation
            private _missing = (_def get "parts") findIf {
                private _cls = _x#0;
                if (_cls isEqualType "") then { _cls = [_cls] };
                (_cls findIf { !isClass (configFile >> "CfgVehicles" >> _x) }) >= 0
            };
            private _empty = ((_def get "type") == "trench" && {!((_def get "piece") in earthworks_pieces)})
                || {(_def get "type") != "trench" && {(_def get "parts") isEqualTo []}};
            if (_missing < 0 && !_empty) then {
                earthworks_defs set [configName _x, _def];
                // the twin with the other side to the left is only reached with F while placing
                if (getNumber (_c >> "hidden") == 0) then { _items pushBack configName _x };
            };
        };
    } forEach ("true" configClasses (_cfg >> "Buildables"));
    if (_items isNotEqualTo []) then {
        earthworks_cats pushBack [_cat, getText (_x >> "name"), getText (_x >> "icon"), getText (_x >> "desc"), _items];
    };
} forEach ("true" configClasses (_cfg >> "Categories"));
// The wheel has a layout of its own (class Wheel): earthworks_cats becomes [id, name, icon, description, [ids], [[name, [ids], [versions]], ...]],
// earthworks_versions: id -> its entry, for what has more than one version
private _plain = earthworks_cats; earthworks_cats = [];
earthworks_versions = createHashMap;
earthworks_wheelVer = createHashMap;        // first id of an entry -> id of the version the player used last
private _layout = ("true" configClasses (_cfg >> "Wheel")) apply {
    private _entries = [];
    {
        (if (_x isEqualType "") then { ["", [_x], [""]] } else { _x }) params ["_label", "_ids", "_names"];
        private _there = []; { if (_x in earthworks_defs) then { _there pushBack _forEachIndex } } forEach _ids;
        if (_there isNotEqualTo []) then { _entries pushBack [_label, _there apply { _ids#_x }, _there apply { _names#_x }] };
    } forEach getArray (_x >> "entries");
    [configName _x, getText (_x >> "name"), getText (_x >> "icon"), getText (_x >> "desc"), getArray (_x >> "takes"), _entries]
};
private _placed = []; { { _placed append (_x#1) } forEach (_x#5) } forEach _layout;
private _taken = [];
{
    _x params ["_id", "_name", "_icon", "_desc", "_takes", "_entries"];
    _taken append _takes;
    { if ((_x#0) in _takes) then { { if !(_x in _placed) then { _entries pushBack ["", [_x], [""]] } } forEach (_x#4) } } forEach _plain;
    private _ids = []; { _ids append (_x#1); if (count (_x#1) > 1) then { private _e = _x; { earthworks_versions set [_x, _e] } forEach (_e#1) } } forEach _entries;
    if (_entries isNotEqualTo []) then { earthworks_cats pushBack [_id, _name, _icon, _desc, _ids, _entries] };
} forEach _layout;
// categories of other addons
{
    _x params ["_id", "_name", "_icon", "_desc", "_ids"];
    _ids = _ids select { !(_x in _placed) };
    if (!(_id in _taken) && {_ids isNotEqualTo []}) then { earthworks_cats pushBack [_id, _name, _icon, _desc, _ids, _ids apply { ["", [_x], [""]] }] };
} forEach _plain;
earthworks_catOf = createHashMap;            // id -> segment of the wheel
{ private _cat = _x#0; { earthworks_catOf set [_x, _cat] } forEach (_x#4) } forEach earthworks_cats;
call earthworks_fnc_rulesRead;
// plain sections that can take the place of each other: [metres from node to node, definition id, piece], shortest first
earthworks_lengths = []; earthworks_tunnelLengths = [];
{
    if ((_y get "fits") > 0) then {
        private _piece = earthworks_pieces get (_y get "piece");
        (_piece get "connectors") params ["_c0", "_c1"];
        ([earthworks_lengths, earthworks_tunnelLengths] select (_piece get "tunnel")) pushBack [0.01 * round (100 * ((_c0 distance2D _c1) + 2 * earthworks_arm)), _x, _y get "piece"];
    };
} forEach earthworks_defs;
earthworks_lengths sort true; earthworks_tunnelLengths sort true;
// hideouts that can also start at the node of a tunnel: [definition id, piece] of the other one
{
    private _other = earthworks_defs getOrDefault [_y get "below", createHashMap];
    if (count _other > 0) then { (earthworks_pieces get (_y get "piece")) set ["below", [_y get "below", _other get "piece"]] };
} forEach earthworks_defs;
