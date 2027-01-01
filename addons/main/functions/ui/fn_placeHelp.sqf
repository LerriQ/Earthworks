/* earthworks_fnc_placeHelp  (client) - help text under the crosshair while placing */
private _d = uiNamespace getVariable ["earthworks_helpDisplay", displayNull];
if (isNull _d) exitWith {};
private _def = earthworks_pl get "def";
private _reason = earthworks_pl get "reason";
private _snapped = (earthworks_pl get "links") isNotEqualTo [];
if ((_def get "link") > 0) exitWith {
    private _plan = earthworks_pl get "plan";
    private _ways = count (earthworks_pl getOrDefault ["routes", []]);
    private _chosen = !isNull (earthworks_pl getOrDefault ["linkA", objNull]);
    private _metres = 0; { _metres = _metres + ((_x#3#0#1) distance2D (_x#3#1#1)) } forEach _plan;
    private _cost = 0; { _cost = _cost + ((earthworks_defs get (_x#4)) get "cost") } forEach _plan;
    if (earthworks_set_simple || earthworks_set_infinite) then { _cost = 0 };
    private _text = if (_reason != "") then { format ["<t color='#ff8060'>%1</t>", _reason] } else {
        format ["<t color='#7dff8a'>%1</t>", if (_chosen) then {
            format ["%1, %2 m%5%4%3", ["1 section", format ["%1 sections", count _plan]] select (count _plan > 1), round _metres, ["", format [" (way %1 of %2)", (earthworks_pl get "way") + 1, _ways]] select (_ways > 1), ["", " to the next node"] select (earthworks_pl getOrDefault ["next", false]), if (_cost > 0) then { format [", cost %1", _cost] } else { "" }]
        } else { "Start at this end" }]
    };
    private _keys = if (_chosen) then { ([[], ["Scroll: other way"]] select (_ways > 1)) + ["LMB: place", "RMB: other start"] } else { ["LMB: start here", "RMB: done"] };
    (_d displayCtrl 1) ctrlSetStructuredText parseText format ["<t align='center' shadow='2'>%1: %2<br/><t size='0.8' color='#d0d0d0'>%3</t></t>", _def get "name", _text, _keys joinString "   |   "];
};
private _keys = if (earthworks_pl get "upgrade") then {
    (if ((_def get "up") == "net") then { ["Look at a section of a trench"] } else { ["Look at the edge where they should go", "F: other side"] }) + ["LMB: place", "RMB: done"]
} else { if (earthworks_pl get "trench") then {
    private _two = (_def get "run") > 1 || {(_def get "piece") in ["bay", "gun", "bunker"]} || {(_def get "mirror") != ""};
    ([["Scroll: turn", "Ctrl+Scroll: fine"], ["Scroll: next direction"]] select _snapped) + ([[], ["F: other side"]] select _two) + ["LMB: place", "RMB: done"]
} else {
    ["Scroll: turn", "Ctrl+Scroll: fine", "Shift+Scroll: height", ["F: level", "F: follow slope"] select (earthworks_pl get "level"), "LMB: place", "RMB: cancel"]
} };
private _same = earthworks_versions getOrDefault [_def get "id", []];
if (_same isNotEqualTo []) then {
    _same params ["", "_ids", "_names"];
    _keys insert [(count _keys) - 2, [format ["R: %1", _names#(((_ids find (_def get "id")) + 1) mod count _ids)]]];
};
private _head = if (_reason == "") then {
    private _part = if (count (earthworks_pl get "plan") > 1) then { format [", %1 sections", earthworks_pl get "count"] } else { "" };
    format ["<t color='#7dff8a'>%1%2%3</t>", _def get "name", _part, ["", " (connected)"] select _snapped]
} else {
    format ["<t color='#ff8060'>%1: %2</t>", _def get "name", _reason]
};
private _cost = if (!earthworks_set_simple && {!earthworks_set_infinite} && {(_def get "cost") > 0}) then {
    private _fob = [(earthworks_pl get "pose")#0, side group player] call earthworks_fnc_nearFob;
    format ["<br/><t size='0.85' color='#f0c060'>Cost %1   FOB has %2</t>", _def get "cost", if (isNull _fob) then { "-" } else { round (_fob getVariable ["earthworks_supply", 0]) }]
} else { "" };
(_d displayCtrl 1) ctrlSetStructuredText parseText format ["<t align='center' shadow='2'>%1%2<br/><t size='0.8' color='#d0d0d0'>%3</t></t>", _head, _cost, _keys joinString "   |   "];
