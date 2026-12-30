waitUntil { !isNull player };

// keep the depot flat on the slope and show where things are
if (!isNil "earthworks_depot1") then { earthworks_depot1 setVectorUp surfaceNormal getPosATL earthworks_depot1 };
{
    _x params ["_name", "_obj", "_type", "_text"];
    private _m = createMarkerLocal [_name, if (_obj isEqualType []) then { _obj } else { getPosATL _obj }];
    _m setMarkerTypeLocal _type;
    _m setMarkerTextLocal _text;
    _m setMarkerColorLocal "ColorBLUFOR";
} forEach [
    ["earthworks_mDepot", earthworks_depot1, "mil_box", "Supply depot"],
    ["earthworks_mRange", earthworks_target2, "mil_objective", "Targets"],
    ["earthworks_mPit", [4992,5069,0], "mil_dot", "Flat spot for a vehicle pit"]
];

// diary entries are listed newest first, so they are added in reverse order
player createDiaryRecord ["Diary", ["Supplies",
    "Trenches are free. Sandbags, guns and most other things need a FOB radio nearby and cost supplies.<br/><br/>"
    + "A new FOB starts with 600 supplies. To bring more, drive the truck within 40 m of the radio, open the scroll menu and choose Unload supplies.<br/><br/>"
    + "To fill the truck again, park it next to the supply depot (see map) and choose Load supplies."]];
player createDiaryRecord ["Diary", ["Controls",
    "Ctrl+B: open the build wheel (also in the scroll menu).<br/>"
    + "Left click or 1-9: pick. Right click: go back.<br/>"
    + "While placing: scroll turns, Shift+scroll raises, F follows the slope, left click places, right click stops.<br/>"
    + "Alt+B: dig or build next to a blueprint. Move to stop.<br/>"
    + "Scroll menu: Dismantle, Order squad to build, Unload supplies.<br/><br/>"
    + "You can change the keys in Options - Controls - Configure Addons - Earthworks."]];
player createDiaryRecord ["Diary", ["Situation",
    "This is a quiet training ground. There are no enemies.<br/><br/>"
    + "You are a combat engineer and lead four riflemen. You have a supply truck, an APC and pop-up targets to the front.<br/><br/>"
    + "Follow the tasks. After the last one you can keep building as long as you like. Try a Vehicle Pit (Trenches) for the APC; the map shows a flat spot for it."]];