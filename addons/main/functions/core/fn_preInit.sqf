/* earthworks_fnc_preInit - shared state for every machine */
earthworks_cellSize = getTerrainInfo#2;
earthworks_cells = createHashMap;        // [ix, iy] -> [original heights, tile -> object, corridors, rooms]
earthworks_whoSet = false; earthworks_leftOut = []; earthworks_swap = createHashMap; earthworks_catOf = createHashMap;     // what the settings say, see earthworks_fnc_rulesRead
earthworks_offsets = createHashMap;      // class -> [height of model centre above ground, bounding box]
// AI soldiers in trenches (functions\ai), on the machine they are local to
earthworks_zones = createHashMap; earthworks_zonesNew = true; earthworks_aiNear = []; earthworks_aiNext = 0; earthworks_aiHeld = []; earthworks_aiLed = []; earthworks_aiLedT = 0; earthworks_aiGraph = []; earthworks_aiDists = createHashMap; earthworks_aiSpots = []; earthworks_aiGaits = createHashMap;
earthworks_blastLog = []; earthworks_blastAmmo = createHashMap;     // explosions near trenches (functions\blast)
if (isNil "earthworks_sites") then { earthworks_sites = [] };     // every blueprint and finished structure (root objects)
if (isNil "earthworks_nodes") then { earthworks_nodes = [] };     // points where trench sections meet, see earthworks_fnc_nodeCreate
if (isNil "earthworks_signs") then { earthworks_signs = [] };     // Deployment Points (functions\deploy)

earthworks_tileShapes = call earthworks_fnc_tileShapes;

// server only
earthworks_verts = createHashMap;        // [ix, iy] -> [original height, id -> [target, stage]]
earthworks_dug = createHashMap;          // id -> [object, corridors, vertices, stage, rooms]
earthworks_nextId = 0;
earthworks_base = createHashMap;         // [ix, iy] -> height without our digging, see earthworks_fnc_vertHeight
earthworks_coverQueue = createHashMap;
earthworks_vertQueue = createHashMap;
earthworks_coverBusy = false;
earthworks_oldFobs = [];                 // [position, side, supplies left] of removed radios
earthworks_hidden = [];                  // bushes and rocks hidden by trenches
earthworks_preHave = [];                 // trenches placed in the editor, see earthworks_fnc_preSync
earthworks_deployHeld = [];              // places given to people who are about to arrive, see earthworks_fnc_deployPlaces

// client only
earthworks_placing = false;
earthworks_working = false;
earthworks_daylight = true;              // colours of the lines
earthworks_target = objNull;             // unfinished or damaged site in reach
earthworks_lookSite = objNull;           // site the player looks at
earthworks_supplyAct = [];               // current supply truck action
earthworks_deployAct = [];               // current travel action, see earthworks_fnc_deployScan
earthworks_openSites = 0;                // unfinished sites of our side nearby
earthworks_ammoNear = false;             // ammo crate in reach
earthworks_inTrench = false;             // the player stands in a trench
earthworks_aiBusy = false;
earthworks_near = []; earthworks_nearT = 0; earthworks_nearN = -1;      // sites within 350 m of the camera, see earthworks_fnc_scan
earthworks_dummies = [];                 // local previews of unfinished structures
earthworks_dummyScan = 0;
earthworks_deco = [];                    // scenery of finished positions, see earthworks_fnc_props
earthworks_shovels = [];                 // [unit, local shovel, visible until]
earthworks_lights = createHashMap;       // lamps of hideouts and tunnels nearby, see earthworks_fnc_hideLights
earthworks_aiRun = 0;                    // number of the current squad order

earthworks_pieces = createHashMap;
{
    earthworks_pieces set [configName _x, createHashMapFromArray [
        ["object", getText (_x >> "object")],
        ["looks", getArray (_x >> "looks")],         // the same piece with other boards and bumps
        ["depth", getNumber (_x >> "depth")],
        ["span", getNumber (_x >> "span")],         // metres from the node to the far end of a long piece with one end
        ["connectors", (getArray (_x >> "connectors")) apply { _x select [0, 3] }],
        ["corridor", getArray (_x >> "corridor")],
        ["rooms", getArray (_x >> "rooms")],
        ["path", getArray (_x >> "path")],
        ["arms", getArray (_x >> "arms")],
        ["roofed", getNumber (_x >> "roofed") > 0],
        ["tunnel", getNumber (_x >> "tunnel") > 0],
        ["levels", (getArray (_x >> "connectors")) apply { _x param [3, 0] }],      // per connector: 0 = trench, 1 = tunnel
        // ways out into tunnels, which every piece may have besides: they come after the connectors in earthworks_links
        ["ports", getArray (_x >> "ports")],
        ["ends", (getArray (_x >> "connectors") + getArray (_x >> "ports")) apply { _x select [0, 3] }],
        ["endLevels", (getArray (_x >> "connectors") + getArray (_x >> "ports")) apply { _x param [3, 0] }],
        ["outline", getArray (_x >> "outline")],
        ["places", getArray (_x >> "places")],
        ["lamps", getArray (_x >> "lamps")],
        ["arrive", getArray (_x >> "arrive")],      // hideouts: free floor for people who are brought there [x, y, heading]
        ["props", (getArray (_x >> "props")) select { isClass (configFile >> "CfgVehicles" >> _x#0) }]
    ]];
} forEach ("true" configClasses (configFile >> "CfgEarthworks" >> "TrenchPieces"));
call earthworks_fnc_upLoad;
earthworks_arm = getNumber (configFile >> "CfgEarthworks" >> "trenchArm");    // metres from a node to the end of a section
earthworks_linkMax = 40;                 // metres between two trenches that can be joined in one go
earthworks_linkMaxTunnel = 60;           // the same below the ground
earthworks_hubs = createHashMap;         // used directions of a node (sorted) -> [hub piece, turns of 30 degrees]
earthworks_tunnelHubs = createHashMap;   // the same for nodes of tunnels
{
    private _hub = _x; private _arms = _y get "arms";
    if (_arms isNotEqualTo []) then {
        for "_r" from 0 to 11 do {
            private _key = _arms apply { (_x / 30 + _r) mod 12 };
            _key sort true;
            ([earthworks_hubs, earthworks_tunnelHubs] select (_y get "tunnel")) set [_key, [_hub, _r]];
        };
    };
} forEach earthworks_pieces;

earthworks_roleWords = [];               // further roles that may build, see earthworks_fnc_settings
call earthworks_fnc_settings;
call earthworks_fnc_loadCatalog;

["earthworks_cell", { _this call earthworks_fnc_showCell }] call CBA_fnc_addEventHandler;
call earthworks_fnc_groundInit;
call earthworks_fnc_grassInit;
if (is3DEN) exitWith { call earthworks_fnc_edenInit };
["earthworks_stroke", { _this call earthworks_fnc_strokeFx }] call CBA_fnc_addEventHandler;
["earthworks_lift", { [{ _this call earthworks_fnc_liftUnits }, _this, 0.4] call CBA_fnc_waitAndExecute }] call CBA_fnc_addEventHandler;
["earthworks_out", { _this call earthworks_fnc_liftThings }] call CBA_fnc_addEventHandler;
["earthworks_vehDamage", { (_this#0) allowDamage true }] call CBA_fnc_addEventHandler;        // see earthworks_fnc_preVehicles
["earthworks_notify", { _this call earthworks_fnc_notify }] call CBA_fnc_addEventHandler;
["earthworks_list", { _this call earthworks_fnc_listGet }] call CBA_fnc_addEventHandler;
["earthworks_upDone", { _this call earthworks_fnc_upDone }] call CBA_fnc_addEventHandler;
["earthworks_deployMove", { _this call earthworks_fnc_deployMove }] call CBA_fnc_addEventHandler;
["earthworks_manPost", { _this call earthworks_fnc_manPost }] call CBA_fnc_addEventHandler;
["earthworks_manFree", { params ["_unit"]; [_unit, false] call earthworks_fnc_aiPost; if (_unit != leader _unit) then { _unit doFollow leader _unit } }] call CBA_fnc_addEventHandler;
if (isServer) then {
    ["earthworks_srvLists", { ["earthworks_list", ["", earthworks_nodes, [], earthworks_sites], _this#0] call CBA_fnc_ownerEvent }] call CBA_fnc_addEventHandler;       // somebody has just joined
    ["earthworks_srvPlace", { _this call earthworks_fnc_srvPlace }] call CBA_fnc_addEventHandler;
    ["earthworks_srvUp", { _this call earthworks_fnc_srvUp }] call CBA_fnc_addEventHandler;
    ["earthworks_srvRun", { _this call earthworks_fnc_srvRun }] call CBA_fnc_addEventHandler;
    ["earthworks_srvLink", { _this call earthworks_fnc_srvLink }] call CBA_fnc_addEventHandler;
    ["earthworks_srvWork", { _this call earthworks_fnc_srvWork }] call CBA_fnc_addEventHandler;
    ["earthworks_srvSupply", { _this call earthworks_fnc_srvSupply }] call CBA_fnc_addEventHandler;
    ["earthworks_srvDeploy", { _this call earthworks_fnc_srvDeploy }] call CBA_fnc_addEventHandler;
    ["earthworks_srvDeployState", { call earthworks_fnc_deployState }] call CBA_fnc_addEventHandler;
};
if (hasInterface) then {
    ["Earthworks", "earthworks_wheel", ["Open build wheel", "Pick something to build. The server decides which roles can"], { call earthworks_fnc_keyWheel }, {},
        [0x30, [false, true, false]]] call CBA_fnc_addKeybind;          // Ctrl+B
    ["Earthworks", "earthworks_dig", ["Dig / build / repair", "Work on the nearest unfinished structure. Press again to stop"], { call earthworks_fnc_keyDig }, {},
        [0x30, [false, false, true]]] call CBA_fnc_addKeybind;          // Alt+B
};
