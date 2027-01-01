// Everything the build wheel offers. Other addons can extend these classes.
//
// parts[]  = {class or {west, east, independent}, {right, forward, up}, heading, mode}
//            mode 0 rises out of the ground while people dig, mode 1 appears when finished (roofs: they would hover)
//            negative "up" = dug in, so that a weapon or a crouching soldier can fire over it
//            CBA_BuildingPos (invisible) = a place for AI: garrison tools (Zeus Enhanced, LAMBS, CBA) find it. Mode 0,
//            because the first part with mode 1 gives the picture in the wheel
// cost     = construction supplies          work = seconds for one ordinary soldier
// plants[] = {right, forward, height} bushes that are only seen, with parts[] that keep the AI from looking through
// fob      = 1 needs a friendly FOB radio   limit = max per FOB (0 = unlimited)
// kin      = what counts together for the limit, kinName = how the wheel calls them all, limitBy = setting that has the limit (earthworks_fnc_limit)
// align    = 1 follows the slope            snap  = length for end-to-end wall snapping
// piece    = trench model (TrenchPieces)    run   = sections placed at once as a zigzag line
// fits     = 1 plain section, one of another length may take its place (earthworks_lengths)
// link     = 1 joins two trenches with as many sections as it takes (earthworks_fnc_linkFrame), 2 = below the ground
// mirror   = the same thing with left and right exchanged (F while placing), hidden = 1 keeps that one out of the wheel
class Categories
{
    class Trenches     { name = "Trenches";     icon = "trench";   desc = "Dug by hand. No supplies and no FOB needed. Sections join at nodes."; };
    class Hideouts     { name = "Underground";  icon = "hideout";  desc = "Rooms and tunnels under the ground, hardly visible from above. They start at a trench."; };
    class Upgrades     { name = "Trench Upgrades"; icon = "upgrade"; desc = "Added to a finished trench, section by section. They cost nothing but time."; };
    class Sandbags     { name = "Sandbags";     icon = "sandbag";  desc = "Quick, cheap cover for infantry."; };
    class Positions    { name = "Firing Positions"; icon = "position"; desc = "Ready-made positions for riflemen and machine guns."; };
    class Hesco        { name = "HESCO";        icon = "hesco";    desc = "Heavy barriers that stop almost anything."; };
    class HescoPos     { name = "HESCO Positions"; icon = "hescopos"; desc = "Emplacements, bunkers and gates built from HESCO."; };
    class Emplacements { name = "Emplacements"; icon = "weapon";   desc = "Crewed weapons behind sandbags."; };
    class Obstacles    { name = "Obstacles";    icon = "obstacle"; desc = "Slow down infantry and vehicles."; };
    class Structures   { name = "Structures";   icon = "bunker";   desc = "Bunkers, towers and camouflage."; };
    class Support      { name = "Support";      icon = "support";  desc = "FOB radio, spawn point, ammo and repairs."; };
};
// What the build wheel shows. entries[] = id, or {name, {ids}, {what the versions are called}}: things that only differ a little share one segment, the
// player changes the version with the mouse wheel in the build wheel or with R while placing (earthworks_fnc_placeVersion).
// takes[] = categories from above: what other addons add to them comes at the end here. A category nobody takes gets a segment of its own.
// Not more than 10 entries each, otherwise there is a second page. The categories above stay what they were: snapping, the editor and other addons use them
class Wheel
{
    class Trenches
    {
        name = "Trenches"; icon = "trench"; desc = "Dug by hand. No supplies and no FOB needed. Sections join at nodes."; takes[] = {"Trenches"};
        entries[] = {{"Trench", {"TrenchStraight", "TrenchShort"}, {"6 m", "4 m"}}, "TrenchConnect", "TrenchZigzag", "TrenchBay", "TrenchGun", "TrenchCovered", "TrenchExit"};
    };
    class Pits
    {
        name = "Pits"; icon = "pit"; desc = "Single holes for two men or a vehicle. No supplies and no FOB needed."; takes[] = {};
        entries[] = {"TrenchFoxhole", {"Vehicle Pit", {"TrenchVehicle", "TrenchVehicleJoin"}, {"On its own", "Behind a trench"}}};
    };
    class Hideouts
    {
        name = "Underground"; icon = "hideout"; desc = "Rooms and tunnels under the ground, hardly visible from above. They start at a trench."; takes[] = {"Hideouts"};
        entries[] = {"HideDugout", "HideShelter", "HideCommand", "HideStore", "HideBunker", "TunnelEntrance", {"Tunnel", {"TunnelStraight", "TunnelShort"}, {"6 m", "4 m"}}, "TunnelConnect"};
    };
    class Upgrades
    {
        name = "Trench Upgrades"; icon = "upgrade"; desc = "Added to a finished trench, section by section. They cost nothing but time."; takes[] = {"Upgrades"};
        entries[] = {"UpNet", "UpParapet", "UpBank", "UpBridge"};
    };
    class Sandbags
    {
        name = "Sandbags"; icon = "sandbag"; desc = "Walls, and ready-made positions for riflemen and machine guns."; takes[] = {"Sandbags", "Positions"};
        entries[] = {{"Low Wall", {"SandbagLong", "SandbagShort", "SandbagRound", "SandbagCorner"}, {"Long", "Short", "Curved", "Corner"}}, {"Tall Wall", {"SandbagTall", "SandbagHole", "SandbagHalf"}, {"Closed", "Firing port", "Half height"}},
            "SandbagPosition", "PosProne", "PosCovered", "PosLine", "PosRing", "PosCamo", "PosSniper", "PosMG"};
    };
    class Hesco
    {
        name = "HESCO"; icon = "hesco"; desc = "Heavy barriers that stop almost anything, and positions, bunkers and gates built from them."; takes[] = {"Hesco", "HescoPos"};
        entries[] = {{"Blocks", {"Hesco1", "Hesco3", "Hesco5"}, {"1 block", "3 blocks", "5 blocks"}}, "HescoBig", {"Rampart", {"HescoWalk", "HescoCorner"}, {"Straight", "Corner"}}, {"Tower", {"HescoTower", "HescoCornerPost"}, {"Watchtower", "Corner tower"}},
            {"Weapon Position", {"HescoMG", "HescoGMG", "HescoAT", "HescoMortar"}, {"MG", "Grenade launcher", "AT missile", "Mortar"}}, "HescoBunker", "HescoShelter", "HescoGate", {"Revetment", {"HescoVehicle", "HescoAmmo"}, {"Vehicle", "Ammo"}}};
    };
    class Emplacements
    {
        name = "Emplacements"; icon = "weapon"; desc = "Crewed weapons behind sandbags."; takes[] = {"Emplacements"};
        entries[] = {{"Machine Gun", {"NestHMG", "GunHMG"}, {"Nest", "No cover"}}, "NestGMG", "NestAT", "NestAA", "MortarPit"};
    };
    class Obstacles
    {
        name = "Obstacles"; icon = "obstacle"; desc = "Slow down infantry and vehicles."; takes[] = {"Obstacles"};
        entries[] = {{"Wire", {"Razorwire", "RazorFence", "LowWire", "TripleWire"}, {"Razor wire", "Fence", "Low wire", "Triple concertina"}}, "Hedgehog", {"Dragon's Teeth", {"DragonTeeth", "DragonTooth"}, {"Row", "Single"}}, "JunkBarricade", "Chicane", "ConcreteWall"};
    };
    class Structures
    {
        name = "Structures"; icon = "bunker"; desc = "Bunkers, towers and camouflage."; takes[] = {"Structures"};
        entries[] = {{"Bunker", {"BunkerSmall", "BunkerLarge"}, {"Small", "Large"}}, "BunkerTower", "PatrolTower", "PosLookout", {"Camo Net", {"CamoNet", "CamoOpen"}, {"Closed", "Open"}}, "CamoVehicle", {"Bushes", {"CamoBush", "CamoBushRow", "CamoBushLow"}, {"One", "Row", "Low row"}}, "CommandPost", "AidStation", "WorkLight"};
    };
    class Support { name = "Support"; icon = "support"; desc = "FOB radio, spawn point, ammo and repairs."; takes[] = {"Support"}; entries[] = {"FobRadio", "Hab", "AmmoCrate", "RepairDepot"}; };
};
class Buildables
{
    class Base { name = ""; desc = ""; category = ""; type = "object"; parts[] = {}; piece = ""; icon = ""; mirror = ""; below = ""; kin = ""; kinName = ""; limitBy = ""; hidden = 0; up = ""; run = 0; fits = 0; link = 0; cost = 0; work = 20; fob = 1; limit = 0; align = 0; snap = 0; maxSlope = 25; onBuilt = ""; onRemoved = ""; };

    // ---------------------------------------------------------------- trenches
    class Trench: Base { category = "Trenches"; type = "trench"; fob = 0; cost = 0; work = 45; align = 1; maxSlope = 33; };
    class TrenchStraight: Trench { name = "Trench"; piece = "straight"; fits = 1; desc = "6 m of trench. Crouch for full cover, step up to shoot. Snaps to every node of a trench, also in the middle: corners and junctions form by themselves."; };
    class TrenchShort: Trench    { name = "Short Trench"; piece = "short"; fits = 1; work = 30; desc = "4 m of trench, for tight corners. Near another trench it takes the length that fits."; };
    #include "buildable_lengths.hpp"
    class TrenchConnect: Trench  { name = "Connect Trenches"; piece = "straight"; icon = "connect"; link = 1; desc = "Joins two trenches or closes a loop: click one end, then look at the other. Finds the way and the lengths by itself, scroll for other ways."; };
    class TrenchZigzag: Trench   { name = "Zigzag Line"; piece = "straight"; icon = "zigzag"; run = 4; desc = "Four sections with hard 60 degree turns in one go. The corners stop fragments. F mirrors the line."; };
    class TrenchBay: Trench      { name = "Firing Bay"; piece = "bay"; work = 70; desc = "8 m of trench, widened for three or four riflemen side by side."; };
    class TrenchGun: Trench      { name = "MG Position"; piece = "gun"; work = 80; desc = "8 m of trench with a raised platform and a low bank in front for a tripod weapon."; };
    class TrenchCovered: Trench  { name = "Covered Trench"; piece = "covered"; work = 100; desc = "Log and earth roof with firing slits on both sides."; };
    class TrenchExit: Trench     { name = "Exit Ramp"; piece = "exit"; work = 30; desc = "Way out to the side or at a corner. Open ends get a ramp by themselves."; };
    class TrenchFoxhole: Trench  { name = "Foxhole"; piece = "foxhole"; work = 45; desc = "Two-man fighting position with a ramp at the back."; };
    class TrenchVehicle: Trench  { name = "Vehicle Pit"; piece = "vehicle"; work = 180; maxSlope = 16; desc = "Hull-down position for tanks and APCs. Drive in from the back."; };
    class TrenchVehicleJoin: Trench { name = "Vehicle Pit at a Trench"; piece = "vehicleT"; work = 200; maxSlope = 16; desc = "Vehicle pit with a doorway to the trench in front of it, for crews, supplies and wounded. Starts at a node of a trench. Drive in from the back."; };
    // ---------------------------------------------------------------- upgrades: they hang on a finished section (functions\upgrade).
    // up = "net", "par" (sandbags), "bank" (earth) or "bridge". The model comes from the section (tools/gen_upgrades.py), parts[] only says what the wheel would show
    class Upgrade: Base { category = "Upgrades"; type = "upgrade"; fob = 0; cost = 0; align = 1; onBuilt = "earthworks_fnc_upChanged"; onRemoved = "earthworks_fnc_upChanged"; };
    class UpNet: Upgrade { name = "Trench Net"; up = "net"; parts[] = {{"earthworks_up_net_straight", {0,0,0}, 0, 0}}; work = 60; desc = "Camouflage net on posts over a trench section, with room to stand and shoot below it. Hides you from above. Also fits over a vehicle pit."; };
    class UpParapet: Upgrade { name = "Sandbag Parapet"; up = "par"; parts[] = {{"earthworks_up_par_straight", {0,0,0}, 0, 0}}; work = 75; desc = "Sandbags with wide firing slots on one edge of a trench section. Aim at the edge that faces the enemy. F takes the other one."; };
    class UpBank: Upgrade { name = "Earth Bank"; up = "bank"; parts[] = {{"earthworks_up_bank_straight", {0,0,0}, 0, 0}}; work = 60; desc = "A solid bank of earth on one edge of a trench section, held by boards. Cover for your back and for people behind the trench. Nobody can shoot over it. F takes the other edge."; };
    class UpBridge: Upgrade { name = "Vehicle Bridge"; up = "bridge"; parts[] = {{"earthworks_up_bridge_straight", {0,0,0}, 0, 0}}; work = 90; desc = "Planks on beams over a straight trench section: vehicles drive across, soldiers walk below. For a trench through a road."; };
    // ---------------------------------------------------------------- hideouts
    class Hideout: Base { category = "Hideouts"; type = "trench"; align = 1; maxSlope = 20; };
    // M = the room on the other side (F while placing). T = the same without stairs, it starts at the node of a tunnel: the wheel takes it
    // by itself when there is no trench to start from ("below"). kin: they all count for the same limit
    class HideDugout: Hideout { name = "Simple Shelter"; piece = "dugout"; mirror = "HideDugoutM"; below = "HideDugoutT"; kin = "HideDugout"; fob = 0; work = 90; desc = "Small dugout of bare earth with two benches: cover from shells and drones for four men, nothing else. Starts at a trench or a tunnel, needs no FOB. F puts the room on the other side."; };
    class HideDugoutM: HideDugout { piece = "dugoutM"; mirror = "HideDugout"; below = "HideDugoutTM"; hidden = 1; };
    class HideDugoutT: HideDugout { piece = "dugoutT"; mirror = "HideDugoutTM"; below = ""; hidden = 1; };
    class HideDugoutTM: HideDugoutT { piece = "dugoutTM"; mirror = "HideDugoutT"; };
    class HideShelter: Hideout { name = "Shelter"; piece = "shelter"; mirror = "HideShelterM"; below = "HideShelterT"; kin = "HideShelter"; cost = 50; work = 150; limit = 4; desc = "Underground room with four bunks and a stove below a roof of logs and earth. Shells on top do no harm. Starts at a trench or a tunnel, a tunnel can go on from its stairs. F puts the room on the other side."; };
    class HideShelterM: HideShelter { piece = "shelterM"; mirror = "HideShelter"; below = "HideShelterTM"; hidden = 1; };
    class HideShelterT: HideShelter { piece = "shelterT"; mirror = "HideShelterTM"; below = ""; hidden = 1; };
    class HideShelterTM: HideShelterT { piece = "shelterTM"; mirror = "HideShelterT"; };
    // deploy = 1: players can travel here, they arrive on the places arrive[] of the piece (tools/gen_hideouts.py)
    class HideCommand: Hideout { name = "Command Post"; piece = "command"; mirror = "HideCommandM"; below = "HideCommandT"; kin = "HideCommand"; cost = 250; work = 300; limit = 2; deploy = 1; desc = "Underground command post with map table, radios and message board. Shells on top do no harm. Starts at a trench or a tunnel, a tunnel can go on from its stairs. F puts the room on the other side."; };
    class HideCommandM: HideCommand { piece = "commandM"; mirror = "HideCommand"; below = "HideCommandTM"; hidden = 1; };
    class HideCommandT: HideCommand { piece = "commandT"; mirror = "HideCommandTM"; below = ""; hidden = 1; };
    class HideCommandTM: HideCommandT { piece = "commandTM"; mirror = "HideCommandT"; };
    class HideStore: Hideout { name = "Ammo and Aid Dugout"; piece = "store"; mirror = "HideStoreM"; below = "HideStoreT"; kin = "HideStore"; cost = 200; work = 260; limit = 2; onBuilt = "earthworks_fnc_storeBuilt"; desc = "Two underground rooms: ammunition on shelves to refill magazines, behind it stretchers for the wounded. With ACE it counts as a medical facility. Starts at a trench or a tunnel, a tunnel can go on from its stairs. F puts the rooms on the other side."; };
    class HideStoreM: HideStore { piece = "storeM"; mirror = "HideStore"; below = "HideStoreTM"; hidden = 1; };
    class HideStoreT: HideStore { piece = "storeT"; mirror = "HideStoreTM"; below = ""; hidden = 1; };
    class HideStoreTM: HideStoreT { piece = "storeTM"; mirror = "HideStoreT"; };
    class HideBunker: Hideout { name = "Large Bunker"; piece = "bunker"; cost = 350; work = 480; limit = 2; desc = "12 m from node to node with stairs at both ends: the trench goes on at the other side. Bunks, table and stove in a room of round logs, and a side room. A tunnel can go on from one of its stairs. F puts the rooms on the other side."; };
    // tunnels (tools/gen_tunnels.py): their nodes lie deeper than those of the trenches, only the entrance joins both
    class Tunnel: Hideout { maxSlope = 20; };
    class TunnelEntrance: Tunnel { name = "Tunnel Entrance"; piece = "tunnelentry"; cost = 20; work = 90; desc = "Stairs from a trench down into a tunnel. On open ground it gets a ramp of its own. Two entrances with tunnels between them make a covered way from one trench to another."; };
    class TunnelStraight: Tunnel { name = "Tunnel"; piece = "tunnel"; fits = 1; cost = 20; work = 90; desc = "6 m of tunnel below the ground, timbered and with a lamp. Goes on from an entrance, the stairs of a hideout or another tunnel, corners and junctions form by themselves. People and vehicles can cross above it."; };
    class TunnelShort: Tunnel    { name = "Short Tunnel"; piece = "tunnelshort"; fits = 1; cost = 15; work = 60; desc = "4 m of tunnel. Near another tunnel it takes the length that fits."; };
    #include "buildable_tunnels.hpp"
    class TunnelConnect: Tunnel  { name = "Tunnel Connection"; piece = "tunnel"; icon = "tunnelconnect"; link = 2; desc = "Joins trenches, hideouts and tunnels below the ground: click one end, then look at the other. Plans the tunnel, and an entrance where an end is a trench. Scroll for other ways."; };
    // ---------------------------------------------------------------- sandbags
    class Sandbag: Base { category = "Sandbags"; align = 1; cost = 10; work = 12; maxSlope = 33; };
    class SandbagLong: Sandbag   { name = "Sandbag Wall"; parts[] = {{"Land_BagFence_Long_F", {0,0,0}, 0, 0}}; snap = 2.90; desc = "3 m chest-high wall. Ends snap together."; };
    class SandbagShort: Sandbag  { name = "Short Wall"; parts[] = {{"Land_BagFence_Short_F", {0,0,0}, 0, 0}}; snap = 1.75; cost = 5; work = 8; desc = "2 m chest-high wall. Ends snap together."; };
    class SandbagRound: Sandbag  { name = "Curved Wall"; parts[] = {{"Land_BagFence_Round_F", {0,0,0}, 180, 0}}; snap = 2.60; desc = "Curved wall for corners and fighting positions."; };
    class SandbagCorner: Sandbag { name = "Corner"; parts[] = {{"Land_BagFence_Corner_F", {0,0,0}, 0, 0}}; cost = 5; work = 8; desc = "Corner piece."; };
    class SandbagTall: Sandbag   { name = "Tall Wall"; parts[] = {{"Land_SandbagBarricade_01_F", {0,0,0}, 0, 0}}; snap = 2.00; cost = 25; work = 25; align = 0; desc = "Full-height wall."; };
    class SandbagHole: Sandbag   { name = "Firing Port"; parts[] = {{"Land_SandbagBarricade_01_hole_F", {0,0,0}, 0, 0}}; snap = 2.00; cost = 25; work = 25; align = 0; desc = "Full-height wall with a firing port."; };
    class SandbagHalf: Sandbag   { name = "Half Wall"; parts[] = {{"Land_SandbagBarricade_01_half_F", {0,0,0}, 0, 0}}; snap = 2.20; cost = 15; work = 16; align = 0; desc = "Thick wall you can shoot over standing."; };
    class SandbagPosition: Sandbag
    {
        name = "Fighting Position"; cost = 25; work = 28;
        parts[] = {{"Land_BagFence_Round_F", {0,1.05,0}, 180, 0}, {"Land_BagFence_Short_F", {-1.45,-0.15,0}, 90, 0}, {"Land_BagFence_Short_F", {1.45,-0.15,0}, 90, 0},
            {"CBA_BuildingPos", {-0.60,0.20,0}, 0, 0}, {"CBA_BuildingPos", {0.60,0.20,0}, 0, 0}};
        desc = "Three-sided position for two soldiers.";
    };

    // ---------------------------------------------------------------- firing positions
    class Position: Base { category = "Positions"; align = 1; cost = 50; work = 45; maxSlope = 15; };
    class PosProne: Position
    {
        name = "Prone Position"; cost = 15; work = 16; maxSlope = 20;
        parts[] = {
            {"Land_BagFence_Short_F", {0,0.55,-0.32}, 0, 0}, {"Land_BagFence_Short_F", {-2.80,0.22,-0.32}, 325, 0}, {"Land_BagFence_Short_F", {2.80,0.22,-0.32}, 35, 0},
            {"Land_BagFence_Long_F", {-1.45,0.50,-0.72}, 0, 0}, {"Land_BagFence_Long_F", {1.45,0.50,-0.72}, 0, 0},
            {"CBA_BuildingPos", {-1.45,-0.60,0}, 0, 0}, {"CBA_BuildingPos", {1.45,-0.60,0}, 0, 0}
        };
        desc = "Knee-high sandbags with two gaps to shoot through lying down.";
    };
    class PosCovered: Position
    {
        name = "Covered Position"; cost = 70; work = 60;
        parts[] = {
            {"Land_SandbagBarricade_01_half_F", {-0.75,1.05,-0.15}, 180, 0}, {"Land_SandbagBarricade_01_half_F", {0.80,1.15,-0.17}, 180, 0},
            {"Land_SandbagBarricade_01_F", {-1.90,-0.05,-0.42}, 90, 0}, {"Land_SandbagBarricade_01_F", {1.90,-0.05,-0.42}, 270, 0},
            {"Land_Pallet_F", {-1.40,0.70,1.98}, 0, 1}, {"Land_Pallet_F", {0,0.70,1.98}, 0, 1}, {"Land_Pallet_F", {1.40,0.70,1.98}, 0, 1},
            {"Land_Pallet_F", {-1.40,-0.70,1.98}, 0, 1}, {"Land_Pallet_F", {0,-0.70,1.98}, 0, 1}, {"Land_Pallet_F", {1.40,-0.70,1.98}, 0, 1},
            {"Land_Sacks_heap_F", {-1.35,0.62,2.08}, 0, 1}, {"Land_Sacks_heap_F", {0,0.62,2.08}, 180, 1}, {"Land_Sacks_heap_F", {1.35,0.62,2.08}, 0, 1},
            {"Land_Sacks_heap_F", {-1.35,-0.60,2.08}, 180, 1}, {"Land_Sacks_heap_F", {0,-0.60,2.08}, 0, 1}, {"Land_Sacks_heap_F", {1.35,-0.60,2.08}, 180, 1},
            {"CBA_BuildingPos", {-0.70,-0.35,0}, 0, 0}, {"CBA_BuildingPos", {0.70,-0.35,0}, 0, 0}
        };
        desc = "Two-man fighting position with overhead cover against shell fragments.";
    };
    class PosLookout: Position
    {
        name = "Observation Post"; cost = 200; work = 110; limit = 4; maxSlope = 12;
        parts[] = {
            {"Land_BagBunker_Small_F", {1.60,1.00,0}, 180, 0},
            {"Land_BagFence_Long_F", {-2.40,2.15,0}, 0, 0}, {"Land_BagFence_Short_F", {-4.10,1.15,0}, 90, 0},
            {"Land_BagFence_Long_F", {3.75,-2.25,0}, 90, 0}, {"Land_BagFence_Long_F", {2.15,-3.70,0}, 0, 0}, {"Land_BagFence_Long_F", {-0.95,-3.70,0}, 0, 0},
            // (not the net with a side that hangs down to the ground: AI soldiers often found no way out below it. Measured)
            {{"CamoNet_BLUFOR_open_F","CamoNet_OPFOR_open_F","CamoNet_INDP_open_F"}, {-0.95,-0.80,-0.15}, 180, 0},
            {"CBA_BuildingPos", {1.60,1.75,0}, 0, 0}, {"CBA_BuildingPos", {0.95,0.50,0}, 300, 0}, {"CBA_BuildingPos", {2.25,0.50,0}, 60, 0}
        };
        // scenery, drawn by every player's game for itself (earthworks_fnc_props). As real objects beside the bunker, which has paths of its
        // own, they keep some soldiers of the AI from finding a way at all (7 of 96 places)
        props[] = {
            {"Land_CampingTable_F", {-2.55,1.37,0}, 0}, {"Land_CampingChair_V1_F", {-2.70,0.65,0}, 190}, {"Land_SatellitePhone_F", {-3.15,1.47,0.82}, 340},
            {"Land_Map_altis_F", {-2.40,1.35,0.825}, 85}, {"Land_PortableLongRangeRadio_F", {-1.92,1.27,0.82}, 35}, {"Land_Compass_F", {-2.00,1.53,0.82}, 20},
            {"Land_Notepad_F", {-2.80,1.11,0.82}, 10}, {"Land_Camping_Light_off_F", {-1.72,1.57,0.82}, 0}, {"Land_Sleeping_bag_brown_F", {-2.75,-2.90,0}, 90},
            {"Land_CanisterPlastic_F", {3.22,-3.18,0}, 10}, {"Land_Ammobox_rounds_F", {3.20,2.30,0}, 30}, {"Land_Ammobox_rounds_F", {3.32,1.95,0}, 75},
            {"Land_Canteen_F", {0.05,2.30,0}, 40}
        };
        desc = "Sandbag lookout with a view to three sides, radio table and sleeping place, all under a camouflage net. Way in: rear left.";
    };
    class PosLine: Position
    {
        name = "Firing Line"; cost = 45; work = 45; snap = 8.70; maxSlope = 20;
        parts[] = {
            {"Land_BagFence_Long_F", {0,0,0}, 0, 0}, {"Land_BagFence_Long_F", {-2.90,0,0}, 0, 0}, {"Land_BagFence_Long_F", {2.90,0,0}, 0, 0},
            {"Land_BagFence_Short_F", {-1.45,-1.00,0}, 90, 0}, {"Land_BagFence_Short_F", {1.45,-1.00,0}, 90, 0}, {"Land_BagFence_Short_F", {4.35,-1.00,0}, 90, 0},
            {"CBA_BuildingPos", {-3.40,-0.85,0}, 0, 0}, {"CBA_BuildingPos", {-2.40,-0.85,0}, 0, 0}, {"CBA_BuildingPos", {-0.50,-0.85,0}, 0, 0}, {"CBA_BuildingPos", {0.50,-0.85,0}, 0, 0},
            {"CBA_BuildingPos", {2.40,-0.85,0}, 0, 0}, {"CBA_BuildingPos", {3.40,-0.85,0}, 0, 0}
        };
        desc = "9 m wall for a squad. Cross walls stop fragments and fire from the flank. Ends snap.";
    };
    class PosRing: Position
    {
        name = "Strongpoint"; cost = 100; work = 80; maxSlope = 12;
        parts[] = {
            {"Land_SandbagBarricade_01_half_F", {0,2.60,-0.20}, 180, 0}, {"Land_SandbagBarricade_01_half_F", {-1.95,1.80,-0.20}, 135, 0}, {"Land_SandbagBarricade_01_half_F", {1.95,1.80,-0.20}, 225, 0},
            {"Land_SandbagBarricade_01_half_F", {-2.75,-0.15,-0.20}, 90, 0}, {"Land_SandbagBarricade_01_half_F", {2.75,-0.15,-0.20}, 270, 0},
            {"Land_SandbagBarricade_01_half_F", {-1.95,-2.10,-0.20}, 45, 0}, {"Land_SandbagBarricade_01_half_F", {0.80,-4.60,-0.20}, 0, 0},
            {"CBA_BuildingPos", {0,1.45,0}, 0, 0}, {"CBA_BuildingPos", {-1.20,0.95,0}, 315, 0}, {"CBA_BuildingPos", {1.20,0.95,0}, 45, 0},
            {"CBA_BuildingPos", {-1.60,-0.30,0}, 270, 0}, {"CBA_BuildingPos", {1.60,-0.30,0}, 90, 0}, {"CBA_BuildingPos", {0.60,-3.40,0}, 180, 0}
        };
        desc = "All-round sandbag ring for a fire team. The entrance is covered.";
    };
    class PosCamo: Position
    {
        name = "Camouflaged Position"; cost = 100; work = 70;
        parts[] = {
            {"Land_BagFence_Long_F", {-1.45,2.10,0}, 0, 0}, {"Land_BagFence_Long_F", {1.45,2.10,0}, 0, 0},
            {"Land_BagFence_Long_F", {-3.75,1.05,0}, 315, 0}, {"Land_BagFence_Long_F", {3.75,1.05,0}, 45, 0},
            {{"CamoNet_BLUFOR_open_F","CamoNet_OPFOR_open_F","CamoNet_INDP_open_F"}, {0,0,-0.40}, 0, 0},
            {"CBA_BuildingPos", {-3.00,0.40,0}, 315, 0}, {"CBA_BuildingPos", {-1.20,1.20,0}, 0, 0}, {"CBA_BuildingPos", {1.20,1.20,0}, 0, 0}, {"CBA_BuildingPos", {3.00,0.40,0}, 45, 0}
        };
        desc = "Sandbags for a fire team under a camouflage net.";
    };
    class PosSniper: Position
    {
        name = "Sniper Hide"; cost = 60; work = 45; limit = 4;
        parts[] = {
            {"Land_BagFence_Short_F", {-1.60,1.50,-0.40}, 350, 0}, {"Land_BagFence_Short_F", {1.60,1.50,-0.40}, 10, 0},
            {{"CamoNet_BLUFOR_open_F","CamoNet_OPFOR_open_F","CamoNet_INDP_open_F"}, {0,0,-1.40}, 0, 0},
            {"CBA_BuildingPos", {-0.45,0.10,0}, 0, 0}, {"CBA_BuildingPos", {0.45,0.10,0}, 0, 0}
        };
        desc = "Low net over a lying position for a sniper and a spotter.";
    };
    class PosMG: Position
    {
        kin = "GunMG"; kinName = "machine guns"; limitBy = "earthworks_set_limMG"; name = "MG Bunker"; cost = 300; work = 120; limit = 2; maxSlope = 10;
        parts[] = {
            {"Land_CncShelter_F", {0,0,0}, 0, 0}, {"Land_CncShelter_F", {0,-1.42,0}, 0, 0},
            {"Land_BagFence_Round_F", {0,1.90,0}, 180, 0}, {"Land_BagFence_Short_F", {-1.45,0.75,0}, 90, 0}, {"Land_BagFence_Short_F", {1.45,0.75,0}, 90, 0},
            {"Land_SandbagBarricade_01_F", {-1.70,-0.75,-0.15}, 90, 0}, {"Land_SandbagBarricade_01_F", {1.70,-0.75,-0.15}, 270, 0},
            {{"B_HMG_01_high_F","O_HMG_01_high_F","I_HMG_01_high_F"}, {0,0.38,0}, 0, 1},
            {"Land_Sacks_heap_F", {-0.55,0.05,2.36}, 90, 1}, {"Land_Sacks_heap_F", {0.55,0.05,2.36}, 270, 1}, {"Land_Sacks_heap_F", {-0.55,-1.40,2.36}, 270, 1}, {"Land_Sacks_heap_F", {0.55,-1.40,2.36}, 90, 1},
            {"CBA_BuildingPos", {0.45,-1.60,0}, 180, 0}
        };
        desc = "Heavy machine gun under a concrete and sandbag roof.";
    };

    // ---------------------------------------------------------------- hesco
    class HescoBase: Base { category = "Hesco"; cost = 30; work = 25; };
    class Hesco1: HescoBase     { name = "Single Block"; parts[] = {{"Land_HBarrier_1_F", {0,0,0}, 0, 0}}; snap = 1.20; cost = 15; work = 12; desc = "One HESCO block."; };
    class Hesco3: HescoBase     { name = "3 Blocks"; parts[] = {{"Land_HBarrier_3_F", {0,0,0}, 0, 0}}; snap = 3.35; cost = 40; work = 28; desc = "Chest-high barrier."; };
    class Hesco5: HescoBase     { name = "5 Blocks"; parts[] = {{"Land_HBarrier_5_F", {0,0,0}, 0, 0}}; snap = 5.55; cost = 60; work = 40; desc = "Long chest-high barrier."; };
    class HescoBig: HescoBase   { name = "Big Wall"; parts[] = {{"Land_HBarrier_Big_F", {0,0,0}, 0, 0}}; snap = 8.45; cost = 120; work = 70; desc = "2.5 m tall. Stops vehicles and blocks sight."; };
    class HescoWalk: HescoBase  { name = "Rampart"; parts[] = {{"Land_HBarrierWall4_F", {0,0,0}, 0, 0}}; cost = 120; work = 75; desc = "Wall with a raised walkway behind it."; };
    class HescoCorner: HescoBase { name = "Rampart Corner"; parts[] = {{"Land_HBarrierWall_corner_F", {0,0,0}, 0, 0}}; cost = 120; work = 75; desc = "Corner for the rampart."; };
    class HescoTower: HescoBase { name = "Watchtower"; parts[] = {{"Land_HBarrierTower_F", {0,0,0}, 180, 0}}; cost = 250; work = 130; limit = 2; maxSlope = 12; desc = "HESCO tower with a covered top."; };

    // ---------------------------------------------------------------- hesco positions
    class HescoPosition: Base { category = "HescoPos"; align = 1; cost = 300; work = 110; limit = 2; maxSlope = 10; };
    class HescoMG: HescoPosition
    {
        kin = "GunMG"; kinName = "machine guns"; limitBy = "earthworks_set_limMG"; name = "HESCO MG"; cost = 280;
        parts[] = {
            {"Land_HBarrier_5_F", {0,2.40,-0.45}, 0, 0}, {"Land_HBarrier_3_F", {-2.90,-0.10,-0.45}, 270, 0}, {"Land_HBarrier_3_F", {2.90,-0.10,-0.45}, 90, 0},
            {{"B_HMG_01_high_F","O_HMG_01_high_F","I_HMG_01_high_F"}, {0,0.20,0}, 0, 1}, {"Land_Pallet_MilBoxes_F", {-1.30,0.75,0}, 90, 1},
            {"CBA_BuildingPos", {1.55,-1.50,0}, 60, 0}, {"CBA_BuildingPos", {-1.55,-1.50,0}, 300, 0}
        };
        desc = "Heavy machine gun in a HESCO ring, open at the back.";
    };
    class HescoGMG: HescoPosition
    {
        kin = "GunGMG"; kinName = "grenade launchers"; limitBy = "earthworks_set_limGMG"; name = "HESCO GMG"; cost = 330;
        parts[] = {
            {"Land_HBarrier_5_F", {0,2.40,-0.45}, 0, 0}, {"Land_HBarrier_3_F", {-2.90,-0.10,-0.45}, 270, 0}, {"Land_HBarrier_3_F", {2.90,-0.10,-0.45}, 90, 0},
            {{"B_GMG_01_high_F","O_GMG_01_high_F","I_GMG_01_high_F"}, {0,0.20,0}, 0, 1}, {"Land_Pallet_MilBoxes_F", {-1.30,0.75,0}, 90, 1},
            {"CBA_BuildingPos", {1.55,-1.50,0}, 60, 0}, {"CBA_BuildingPos", {-1.55,-1.50,0}, 300, 0}
        };
        desc = "Automatic grenade launcher in a HESCO ring, open at the back.";
    };
    class HescoAT: HescoPosition
    {
        kin = "GunAT"; kinName = "AT missiles"; limitBy = "earthworks_set_limAT"; name = "HESCO AT"; cost = 600; work = 130; limit = 1;
        parts[] = {
            {"Land_HBarrier_5_F", {0,2.30,-0.65}, 0, 0}, {"Land_HBarrier_3_F", {-2.90,-0.20,0}, 270, 0}, {"Land_HBarrier_3_F", {2.90,-0.20,0}, 90, 0},
            {{"B_static_AT_F","O_static_AT_F","I_static_AT_F"}, {0,0.20,0}, 0, 1},
            {"CBA_BuildingPos", {1.60,-1.30,0}, 60, 0}
        };
        desc = "Guided anti-tank launcher between high HESCO walls.";
    };
    class HescoMortar: HescoPosition
    {
        kin = "GunMortar"; kinName = "mortars"; limitBy = "earthworks_set_limMortar"; name = "HESCO Mortar Pit"; cost = 420; work = 160; maxSlope = 8;
        parts[] = {
            {"Land_HBarrier_5_F", {0,3.10,0}, 0, 0}, {"Land_HBarrier_5_F", {-3.65,-0.55,0}, 270, 0}, {"Land_HBarrier_5_F", {3.65,-0.55,0}, 90, 0}, {"Land_HBarrier_3_F", {-1.15,-3.30,0}, 180, 0},
            {{"B_Mortar_01_F","O_Mortar_01_F","I_Mortar_01_F"}, {0,0,0}, 0, 1}, {"Land_Pallet_MilBoxes_F", {-2.00,1.45,0}, 0, 1},
            {"CBA_BuildingPos", {1.70,-2.40,0}, 90, 0}
        };
        desc = "82 mm mortar behind chest-high HESCO on all sides.";
    };
    class HescoBunker: HescoPosition
    {
        name = "HESCO Bunker"; cost = 380; work = 200; maxSlope = 8;
        parts[] = {
            {"Land_CncShelter_F", {0,0,0}, 0, 0}, {"Land_CncShelter_F", {-2.40,0,0}, 0, 0}, {"Land_CncShelter_F", {2.40,0,0}, 0, 0},
            {"Land_HBarrier_3_F", {-1.72,1.85,-0.50}, 0, 0}, {"Land_HBarrier_3_F", {1.72,1.85,-0.50}, 0, 0},
            {"Land_HBarrier_3_F", {-4.35,0.10,0}, 270, 0}, {"Land_HBarrier_3_F", {4.35,0.10,0}, 90, 0}, {"Land_HBarrier_3_F", {-4.35,0.10,1.30}, 270, 0}, {"Land_HBarrier_3_F", {4.35,0.10,1.30}, 90, 0},
            {"Land_Sacks_heap_F", {-2.75,0.05,2.36}, 0, 1}, {"Land_Sacks_heap_F", {-1.38,0.05,2.36}, 180, 1}, {"Land_Sacks_heap_F", {0,0.05,2.36}, 0, 1}, {"Land_Sacks_heap_F", {1.38,0.05,2.36}, 180, 1}, {"Land_Sacks_heap_F", {2.75,0.05,2.36}, 0, 1},
            {"CBA_BuildingPos", {-2.40,-0.70,0}, 0, 0}, {"CBA_BuildingPos", {0,-0.70,0}, 0, 0}, {"CBA_BuildingPos", {2.40,-0.70,0}, 0, 0}
        };
        desc = "Three firing bays under a concrete roof between HESCO walls.";
    };
    class HescoShelter: HescoPosition
    {
        name = "Blast Shelter"; cost = 300; work = 180; maxSlope = 8;
        parts[] = {
            {"Land_HBarrier_5_F", {-2.20,0,0}, 270, 0}, {"Land_HBarrier_5_F", {2.20,0,0}, 90, 0}, {"Land_HBarrier_5_F", {-2.20,0,1.30}, 270, 0}, {"Land_HBarrier_5_F", {2.20,0,1.30}, 90, 0},
            {"Land_HBarrier_3_F", {0,2.95,0}, 0, 0}, {"Land_HBarrier_3_F", {0,2.95,1.30}, 0, 0}, {"Land_HBarrier_3_F", {0,-6.80,0}, 180, 0}, {"Land_HBarrier_3_F", {0,-6.80,1.30}, 180, 0},
            {"Land_Pallet_F", {-1.40,1.45,2.50}, 0, 1}, {"Land_Pallet_F", {0,1.45,2.50}, 0, 1}, {"Land_Pallet_F", {1.40,1.45,2.50}, 0, 1},
            {"Land_Pallet_F", {-1.40,0.05,2.50}, 0, 1}, {"Land_Pallet_F", {0,0.05,2.50}, 0, 1}, {"Land_Pallet_F", {1.40,0.05,2.50}, 0, 1},
            {"Land_Pallet_F", {-1.40,-1.35,2.50}, 0, 1}, {"Land_Pallet_F", {0,-1.35,2.50}, 0, 1}, {"Land_Pallet_F", {1.40,-1.35,2.50}, 0, 1},
            {"Land_Sacks_heap_F", {-0.72,1.45,2.60}, 0, 1}, {"Land_Sacks_heap_F", {0.72,1.45,2.60}, 180, 1}, {"Land_Sacks_heap_F", {-0.72,0.10,2.60}, 180, 1}, {"Land_Sacks_heap_F", {0.72,0.10,2.60}, 0, 1},
            {"Land_Sacks_heap_F", {-0.72,-1.25,2.60}, 0, 1}, {"Land_Sacks_heap_F", {0.72,-1.25,2.60}, 180, 1},
            {"CBA_BuildingPos", {-0.75,1.30,0}, 180, 0}, {"CBA_BuildingPos", {0.75,1.30,0}, 180, 0}, {"CBA_BuildingPos", {-0.75,0,0}, 180, 0}, {"CBA_BuildingPos", {0.75,0,0}, 180, 0},
            {"CBA_BuildingPos", {-0.75,-1.30,0}, 180, 0}, {"CBA_BuildingPos", {0.75,-1.30,0}, 180, 0}
        };
        desc = "Room for eight behind double HESCO and under a sandbag roof. Go here when shells fall.";
    };
    class HescoCornerPost: HescoPosition
    {
        name = "Corner Tower"; cost = 450; work = 230; limit = 4; maxSlope = 8;
        parts[] = {
            {"Land_HBarrierTower_F", {0,0,0}, 180, 0}, {"Land_HBarrier_Big_F", {-6.10,-1.40,-0.10}, 315, 0}, {"Land_HBarrier_Big_F", {6.10,-1.40,-0.10}, 45, 0}
        };
        desc = "Watchtower for the corner of a base, with a tall wall to both sides.";
    };
    class HescoGate: HescoPosition
    {
        name = "Entry Control Point"; cost = 350; work = 190; maxSlope = 7;
        parts[] = {
            {"Land_HBarrierWall4_F", {-6.00,0,0}, 0, 0}, {"Land_HBarrierWall4_F", {6.00,0,0}, 0, 0},
            {"Land_BarGate_F", {1.40,0.40,0}, 0, 1},
            {"Land_CncBarrier_stripes_F", {-3.60,4.00,0}, 75, 0}, {"Land_CncBarrier_stripes_F", {3.60,4.00,0}, 285, 0},
            {"Land_Sign_WarningMilitaryArea_F", {-4.70,3.10,0}, 180, 0},
            {"Land_BagFence_Round_F", {4.40,-3.10,0}, 90, 0}, {"Land_PortableLight_double_F", {-3.60,-1.60,0}, 180, 0},
            {"CBA_BuildingPos", {-5.40,0.10,1.25}, 0, 0}, {"CBA_BuildingPos", {5.40,0.10,1.25}, 0, 0}, {"CBA_BuildingPos", {5.30,-3.10,0}, 270, 0}
        };
        desc = "Gate for vehicles between two ramparts. The bar opens by hand.";
    };
    class HescoVehicle: HescoPosition
    {
        name = "Vehicle Revetment"; cost = 320; work = 180; limit = 4; maxSlope = 8;
        parts[] = {
            {"Land_HBarrier_Big_F", {-4.20,0,-0.10}, 270, 0}, {"Land_HBarrier_Big_F", {4.20,0,-0.10}, 90, 0}, {"Land_HBarrier_5_F", {0,3.55,0}, 0, 0}
        };
        desc = "Parking bay for one tank or truck. The gun fires over the low front.";
    };
    class HescoAmmo: HescoPosition
    {
        name = "Ammo Revetment"; cost = 400; work = 150; limit = 1; maxSlope = 8;
        parts[] = {
            {"Land_HBarrier_5_F", {0,2.40,0}, 0, 0}, {"Land_HBarrier_3_F", {-2.90,-0.10,0}, 270, 0}, {"Land_HBarrier_3_F", {2.90,-0.10,0}, 90, 0},
            {"Land_HBarrier_5_F", {0,2.40,1.30}, 0, 0}, {"Land_HBarrier_3_F", {-2.90,-0.10,1.30}, 270, 0}, {"Land_HBarrier_3_F", {2.90,-0.10,1.30}, 90, 0},
            {{"Box_NATO_AmmoVeh_F","Box_East_AmmoVeh_F","Box_IND_AmmoVeh_F"}, {0,0.60,0}, 0, 1}, {{"Box_NATO_Ammo_F","Box_East_Ammo_F","Box_IND_Ammo_F"}, {-1.50,0.60,0}, 0, 1}, {{"Box_NATO_Ammo_F","Box_East_Ammo_F","Box_IND_Ammo_F"}, {1.50,0.60,0}, 0, 1}
        };
        onBuilt = "earthworks_fnc_ammoBuilt";
        desc = "Ammo store behind HESCO. Rearms vehicles next to it and soldiers.";
    };

    // ---------------------------------------------------------------- emplacements
    class Emplacement: Base { category = "Emplacements"; cost = 200; work = 60; limit = 2; maxSlope = 15; };
    class NestHMG: Emplacement
    {
        kin = "GunMG"; kinName = "machine guns"; limitBy = "earthworks_set_limMG"; name = "MG Nest";
        parts[] = {{"Land_BagFence_Round_F", {0,1.45,0}, 180, 0}, {"Land_BagFence_Short_F", {-1.45,0.25,0}, 90, 0}, {"Land_BagFence_Short_F", {1.45,0.25,0}, 90, 0}, {{"B_HMG_01_high_F","O_HMG_01_high_F","I_HMG_01_high_F"}, {0,-0.05,0}, 0, 1}};
        desc = "Heavy machine gun behind sandbags.";
    };
    class NestGMG: Emplacement
    {
        kin = "GunGMG"; kinName = "grenade launchers"; limitBy = "earthworks_set_limGMG"; name = "Grenade Launcher"; cost = 250;
        parts[] = {{"Land_BagFence_Round_F", {0,1.45,0}, 180, 0}, {"Land_BagFence_Short_F", {-1.45,0.25,0}, 90, 0}, {"Land_BagFence_Short_F", {1.45,0.25,0}, 90, 0}, {{"B_GMG_01_high_F","O_GMG_01_high_F","I_GMG_01_high_F"}, {0,-0.05,0}, 0, 1}};
        desc = "Automatic grenade launcher behind sandbags.";
    };
    class NestAT: Emplacement
    {
        kin = "GunAT"; kinName = "AT missiles"; limitBy = "earthworks_set_limAT"; name = "AT Missile"; cost = 500; work = 80; limit = 1;
        parts[] = {{"Land_BagFence_Round_F", {0,1.60,0}, 180, 0}, {"Land_BagFence_Short_F", {-1.45,0.40,0}, 90, 0}, {"Land_BagFence_Short_F", {1.45,0.40,0}, 90, 0}, {{"B_static_AT_F","O_static_AT_F","I_static_AT_F"}, {0,0,0}, 0, 1}};
        desc = "Guided anti-tank launcher.";
    };
    class NestAA: Emplacement
    {
        kin = "GunAA"; kinName = "AA missiles"; limitBy = "earthworks_set_limAA"; name = "AA Missile"; cost = 400; work = 80; limit = 1;
        parts[] = {{"Land_BagFence_Round_F", {0,1.60,0}, 180, 0}, {"Land_BagFence_Short_F", {-1.45,0.40,0}, 90, 0}, {"Land_BagFence_Short_F", {1.45,0.40,0}, 90, 0}, {{"B_static_AA_F","O_static_AA_F","I_static_AA_F"}, {0,0,0}, 0, 1}};
        desc = "Guided anti-air launcher.";
    };
    class MortarPit: Emplacement
    {
        kin = "GunMortar"; kinName = "mortars"; limitBy = "earthworks_set_limMortar"; name = "Mortar Pit"; cost = 300; work = 80;
        parts[] = {{"Land_BagFence_Round_F", {0,1.60,0}, 180, 0}, {"Land_BagFence_Round_F", {-1.60,0,0}, 90, 0}, {"Land_BagFence_Round_F", {1.60,0,0}, 270, 0}, {{"B_Mortar_01_F","O_Mortar_01_F","I_Mortar_01_F"}, {0,0,0}, 0, 1}};
        desc = "82 mm mortar in a sandbag ring, open at the back.";
    };
    class GunHMG: Emplacement
    {
        kin = "GunMG"; kinName = "machine guns"; limitBy = "earthworks_set_limMG"; name = "MG, no cover"; cost = 150; work = 25;
        parts[] = {{{"B_HMG_01_high_F","O_HMG_01_high_F","I_HMG_01_high_F"}, {0,0,0}, 0, 0}};
        desc = "Bare tripod. Put it in a bunker or on the platform of an MG position (Trenches).";
    };

    // ---------------------------------------------------------------- obstacles
    class Obstacle: Base { category = "Obstacles"; cost = 15; work = 15; align = 1; maxSlope = 33; };
    class Razorwire: Obstacle  { name = "Razor Wire"; parts[] = {{"Land_Razorwire_F", {0,0,0}, 0, 0}}; snap = 7.80; desc = "8 m of razor wire. Ends snap together."; };
    class Hedgehog: Obstacle   { name = "Tank Trap"; parts[] = {{"Land_CzechHedgehog_01_new_F", {0,0,0}, 0, 0}}; cost = 20; work = 12; desc = "Steel hedgehog."; };
    class DragonTooth: Obstacle { name = "Dragon's Tooth"; parts[] = {{"Land_DragonsTeeth_01_1x1_new_F", {0,0,0}, 0, 0}}; cost = 25; desc = "Concrete anti-tank block."; };
    class DragonTeeth: Obstacle { name = "Dragon's Teeth"; parts[] = {{"Land_DragonsTeeth_01_4x2_new_F", {0,0,0}, 0, 0}}; snap = 11.0; cost = 120; work = 70; desc = "10 m double row of anti-tank blocks."; };
    class RazorFence: Obstacle { name = "Razor Fence"; parts[] = {{"Land_Mil_WiredFence_F", {0,0,0}, 0, 0}}; snap = 7.85; cost = 40; work = 35; align = 0; desc = "Tall military fence."; };
    class JunkBarricade: Obstacle { name = "Barricade"; parts[] = {{"Land_Barricade_01_4m_F", {0,0,0}, 0, 0}}; snap = 3.20; cost = 15; work = 20; desc = "Improvised road block."; };
    class LowWire: Obstacle
    {
        name = "Low Wire"; cost = 40; work = 40; snap = 7.80;
        parts[] = {{"Land_Razorwire_F", {0,0,-0.85}, 0, 0}, {"Land_Razorwire_F", {0,-1.70,-0.85}, 0, 0}, {"Land_Razorwire_F", {0,1.70,-0.85}, 180, 0}};
        desc = "Belt of knee-high wire. Slows people down, blocks nobody's view. Ends snap.";
    };
    class TripleWire: Obstacle
    {
        name = "Triple Concertina"; cost = 40; work = 40; snap = 7.80;
        parts[] = {{"Land_Razorwire_F", {0,-0.55,0}, 0, 0}, {"Land_Razorwire_F", {0,0.55,0}, 0, 0}, {"Land_Razorwire_F", {0,0,0.75}, 0, 0}};
        desc = "Two rolls with a third on top. Ends snap together.";
    };
    class Chicane: Obstacle
    {
        name = "Chicane"; cost = 70; work = 60; limit = 4; maxSlope = 12;
        parts[] = {
            {"Land_CncBarrier_stripes_F", {-0.30,4.50,0}, 0, 0}, {"Land_CncBarrier_stripes_F", {-2.90,4.50,0}, 0, 0}, {"Land_CncBarrier_stripes_F", {0.30,-4.50,0}, 0, 0}, {"Land_CncBarrier_stripes_F", {2.90,-4.50,0}, 0, 0},
            {"Land_CzechHedgehog_01_old_F", {5.90,4.50,0}, 20, 0}, {"Land_CzechHedgehog_01_old_F", {-5.90,-4.50,0}, 50, 0}
        };
        desc = "Road block. Vehicles have to snake through slowly.";
    };
    class ConcreteWall: Obstacle { name = "Blast Wall"; parts[] = {{"Land_CncBarrierMedium4_F", {0,0,0}, 0, 0}}; snap = 7.30; cost = 80; work = 55; align = 0; desc = "7 m of man-high concrete. Ends snap together."; };

    // ---------------------------------------------------------------- structures
    class Structure: Base { category = "Structures"; cost = 150; work = 70; maxSlope = 14; };
    class BunkerSmall: Structure { name = "Small Bunker"; parts[] = {{"Land_BagBunker_Small_F", {0,0,0}, 180, 0}}; limit = 4; desc = "Sandbag bunker with a firing slit."; };
    class BunkerLarge: Structure { name = "Large Bunker"; parts[] = {{"Land_BagBunker_Large_F", {0,0,0}, 180, 0}}; cost = 350; work = 140; limit = 2; maxSlope = 9; desc = "Command bunker for a whole squad."; };
    class BunkerTower: Structure { name = "Bunker Tower"; parts[] = {{"Land_BagBunker_Tower_F", {0,0,0}, 180, 0}}; cost = 300; work = 130; limit = 2; maxSlope = 10; desc = "Two-storey sandbag tower."; };
    class PatrolTower: Structure { name = "Patrol Tower"; parts[] = {{{"Land_Cargo_Patrol_V1_F","Land_Cargo_Patrol_V3_F","Land_Cargo_Patrol_V1_F"}, {0,0,0}, 180, 0}}; cost = 300; work = 130; limit = 2; desc = "Tall observation post."; };
    class CamoNet: Structure { name = "Camo Net"; parts[] = {{{"CamoNet_BLUFOR_F","CamoNet_OPFOR_F","CamoNet_INDP_F"}, {0,0,0}, 0, 0}}; cost = 40; work = 30; maxSlope = 20; desc = "Hides a position from above."; };
    class CamoOpen: Structure { name = "Open Camo Net"; parts[] = {{{"CamoNet_BLUFOR_open_F","CamoNet_OPFOR_open_F","CamoNet_INDP_open_F"}, {0,0,0}, 0, 0}}; cost = 60; work = 40; maxSlope = 20; desc = "Wide net, open on the sides."; };
    class CamoVehicle: Structure { name = "Vehicle Cover"; parts[] = {{{"CamoNet_BLUFOR_big_F","CamoNet_OPFOR_big_F","CamoNet_INDP_big_F"}, {0,0,0}, 0, 0}}; cost = 80; work = 50; maxSlope = 16; desc = "Large net for a tank or truck."; };
    // plants[] = {right, forward, height}: what suits the map (earthworks_fnc_plant), every player's game puts them there for itself
    class Bushes: Structure { cost = 0; fob = 0; align = 1; maxSlope = 45; };
    class CamoBush: Bushes { name = "Bush"; work = 6; parts[] = {{"earthworks_bush", {0,0,0}, 0, 0}}; plants[] = {{0,0,1.15}}; desc = "A bush that grows on this map, to break up a position: in front of a trench, on its bank, beside a bunker. Nobody sees through it, bullets pass. Needs no FOB."; };
    class CamoBushRow: Bushes { name = "Row of Bushes"; work = 16; parts[] = {{"earthworks_bush", {-1.95,0.10,0}, 0, 0}, {"earthworks_bush", {-0.65,-0.12,0}, 0, 0}, {"earthworks_bush", {0.62,0.12,0}, 0, 0}, {"earthworks_bush", {1.90,-0.05,0}, 0, 0}}; plants[] = {{-1.95,0.10,1.05}, {-0.65,-0.12,1.30}, {0.62,0.12,0.95}, {1.90,-0.05,1.20}}; desc = "5 m of bushes that grow on this map. Nobody sees through them, bullets pass. Needs no FOB."; };
    class CamoBushLow: Bushes { name = "Low Bushes"; work = 12; parts[] = {{"earthworks_bush", {-1.50,0.05,-0.35}, 0, 0}, {"earthworks_bush", {-0.45,-0.10,-0.35}, 0, 0}, {"earthworks_bush", {0.55,0.10,-0.35}, 0, 0}, {"earthworks_bush", {1.55,-0.06,-0.35}, 0, 0}}; plants[] = {{-1.95,0.06,0.55}, {-1.20,-0.10,0.68}, {-0.45,0.08,0.50}, {0.35,-0.08,0.62}, {1.10,0.08,0.52}, {1.85,-0.04,0.66}}; desc = "4 m of low bushes that you can shoot over, for the bank of a trench. Needs no FOB."; };
    class CommandPost: Structure
    {
        name = "Command Post"; cost = 260; work = 150; limit = 1; align = 1; maxSlope = 8;
        parts[] = {
            {"Land_HBarrier_5_F", {0,3.20,0}, 0, 0}, {"Land_HBarrier_3_F", {-3.40,1.05,0}, 270, 0}, {"Land_HBarrier_3_F", {3.40,1.05,0}, 90, 0},
            {{"CamoNet_BLUFOR_open_F","CamoNet_OPFOR_open_F","CamoNet_INDP_open_F"}, {0,0,-0.40}, 0, 0},
            {"Land_MapBoard_F", {-1.75,1.30,0}, 325, 1},
            {"Land_CampingTable_F", {0,1.65,0}, 0, 0}, {"Land_CampingTable_F", {1.95,0.60,0}, 90, 0}, {"Land_CampingChair_V2_F", {0,0.85,0}, 180, 0}, {"Land_CampingChair_V2_F", {1.15,0.60,0}, 270, 0},
            {"Land_Laptop_unfolded_F", {-0.40,1.60,0.82}, 180, 1}, {"Land_PortableLongRangeRadio_F", {0.45,1.65,0.82}, 0, 1}, {"Land_FMradio_F", {1.95,1.10,0.82}, 270, 1}, {"Land_Camping_Light_off_F", {1.95,0.10,0.82}, 0, 1},
            {"Land_Portable_generator_F", {-3.00,-1.60,0}, 90, 0},
            {"CBA_BuildingPos", {-0.90,0.70,0}, 0, 0}, {"CBA_BuildingPos", {0.90,-0.60,0}, 90, 0}
        };
        desc = "Tables, map board and radios behind HESCO, under a net.";
    };
    class AidStation: Structure
    {
        name = "Aid Station"; cost = 340; work = 140; limit = 1; maxSlope = 6;
        parts[] = {
            {"Land_Medevac_house_V1_F", {0,0,0}, 0, 0}, {"Land_HBarrier_5_F", {0,4.50,-0.30}, 0, 0},
            {"Land_HBarrier_3_F", {-4.20,1.90,-0.30}, 270, 0}, {"Land_HBarrier_3_F", {4.20,1.90,-0.30}, 90, 0}
        };
        desc = "Medical container behind HESCO. With ACE it counts as a medical facility.";
    };
    class WorkLight: Structure { name = "Work Light"; parts[] = {{"Land_PortableLight_double_F", {0,0,0}, 180, 0}}; cost = 10; work = 8; maxSlope = 20; desc = "Portable flood light."; };

    // ---------------------------------------------------------------- support
    class SupportBase: Base { category = "Support"; maxSlope = 14; };
    class FobRadio: SupportBase
    {
        name = "FOB Radio"; fob = 0; cost = 0; work = 30;
        parts[] = {{"Land_Pallet_MilBoxes_F", {0,0,0}, 0, 0}, {"Land_SatelliteAntenna_01_F", {1.65,0.10,0}, 0, 1}, {"Land_BagFence_Long_F", {0.10,1.20,0}, 0, 0}, {"Land_BagFence_Short_F", {-1.35,0.1,0}, 90, 0}};
        onBuilt = "earthworks_fnc_fobBuilt"; onRemoved = "earthworks_fnc_fobRemoved";
        desc = "Start here. Creates a FOB: everything else is built around it.";
    };
    class Hab: SupportBase
    {
        name = "HAB (spawn point)"; cost = 400; work = 110; limit = 1; maxSlope = 9;
        parts[] = {{{"Land_Cargo_House_V1_F","Land_Cargo_House_V3_F","Land_Cargo_House_V1_F"}, {0,0,0}, 0, 0}};
        onBuilt = "earthworks_fnc_habBuilt"; onRemoved = "earthworks_fnc_habRemoved";
        desc = "Respawn point for your side. Blocked while two or more enemies are close.";
    };
    class AmmoCrate: SupportBase
    {
        name = "Ammo Crate"; cost = 50; work = 12; limit = 4; maxSlope = 20;
        parts[] = {{{"Box_NATO_Ammo_F","Box_East_Ammo_F","Box_IND_Ammo_F"}, {0,0,0}, 0, 0}};
        onBuilt = "earthworks_fnc_ammoBuilt";
        desc = "Use it to refill magazines for the weapons you carry.";
    };
    class RepairDepot: SupportBase
    {
        name = "Repair Depot"; cost = 350; work = 100; limit = 1; maxSlope = 9;
        parts[] = {{{"Land_RepairDepot_01_green_F","Land_RepairDepot_01_tan_F","Land_RepairDepot_01_green_F"}, {0,0,0}, 0, 0}};
        desc = "Repairs, refuels and rearms vehicles parked next to it.";
    };
};
