/* earthworks_fnc_settings - CBA addon options */
private _add = {
    params ["_name", "_type", "_title", "_tip", "_sub", "_value", ["_global", 1], ["_changed", {}]];
    [_name, _type, [_title, _tip], ["Earthworks", _sub], _value, _global, _changed] call CBA_fnc_addSetting;
};
["earthworks_set_simple", "CHECKBOX", "Simple building: everything, anywhere", "On: no FOB radio, no HAB, no supplies and no limits. Every structure can be built anywhere, free of charge.", "Building system", false] call _add;
["earthworks_set_infinite", "CHECKBOX", "Unlimited supplies in FOBs", "On: FOBs never run out and supply trucks are not needed. Structures still need a FOB radio nearby, and the limits per FOB still count.", "Building system", false] call _add;
["earthworks_set_role", "LIST", "Who can use the build wheel", "Everybody can always help to dig and build. The settings below add more roles to this choice. 'Nobody' switches the wheel off for all players, whatever is chosen below: for missions with ready-made trenches.", "Who can build",
    [[0, 1, 2, 3], ["Engineers", "Engineers and squad leaders", "Everybody", "Nobody"], 0]] call _add;
["earthworks_set_roleMedic", "CHECKBOX", "Medics too", "Medics can use the build wheel.", "Who can build", false] call _add;
["earthworks_set_roleExplosive", "CHECKBOX", "Explosive specialists too", "Explosive specialists can use the build wheel.", "Who can build", false] call _add;
["earthworks_set_roleNames", "EDITBOX", "More roles", "Names of other roles that can use the build wheel, separated by commas. Example: Autorifleman, Team Leader, Rifleman (AT). It compares them with the role in the lobby and with the soldier's type; a part of the name is enough.", "Who can build", "", 1, {
    earthworks_roleWords = (((_this param [0, ""]) splitString ",;") apply { toLower trim _x }) - [""];
}] call _add;
["earthworks_set_needTool", "CHECKBOX", "Digging needs an entrenching tool", "Requires the ACE entrenching tool in the inventory. Ignored without ACE Trenches.", "Rules", false] call _add;
["earthworks_set_reach", "SLIDER", "Placement reach (m)", "How far away from you a blueprint can be placed.", "Rules", [8, 60, 25, 0]] call _add;
["earthworks_set_speed", "SLIDER", "Build speed", "Multiplier for all building and digging.", "Rules", [0.25, 10, 1, 2]] call _add;
["earthworks_set_engineer", "SLIDER", "Engineer speed bonus", "How much faster engineers work.", "Rules", [1, 5, 2, 1]] call _add;
["earthworks_set_refund", "SLIDER", "Refund when dismantling", "Share of the supplies that is returned.", "Rules", [0, 1, 0.8, 0, true]] call _add;
["earthworks_set_ai", "CHECKBOX", "AI squad members can build", "Adds the 'Order squad to build' action.", "Rules", true] call _add;
["earthworks_set_blast", "CHECKBOX", "Trenches protect against shells", "Explosions and their fragments do not hurt people behind earth: neither from outside nor around a corner.", "Rules", true] call _add;
["earthworks_set_startSupply", "SLIDER", "Supplies in a new FOB", "Construction supplies a FOB radio starts with.", "FOB", [0, 5000, 600, 0]] call _add;
["earthworks_set_fobRadius", "SLIDER", "FOB build radius (m)", "", "FOB", [25, 1000, 300, 0]] call _add;
["earthworks_set_fobSpacing", "SLIDER", "Minimum distance between FOBs (m)", "Counts for radios of the same side.", "FOB", [0, 2000, 400, 0]] call _add;
["earthworks_set_truck", "SLIDER", "Supplies per truck", "Every truck starts with a full load.", "FOB", [0, 5000, 1500, 0]] call _add;
["earthworks_set_deploy", "CHECKBOX", "Travel between HQ and hideouts", "Players who look at a Deployment Point can go to every finished hideout of their side with a Command Post, and back.", "Deployment", true] call _add;
["earthworks_set_deployEnemy", "SLIDER", "Blocked by enemies within (m)", "Nobody can travel to or from a hideout while living enemies are this close to it. 0 = never blocked.", "Deployment", [0, 300, 50, 0]] call _add;
["earthworks_set_deployDelay", "SLIDER", "Delay before leaving (s)", "Whoever walks away in this time stays.", "Deployment", [0, 30, 3, 0]] call _add;
["earthworks_set_deployAI", "CHECKBOX", "AI of the group comes along", "AI soldiers within 15 m of the player who leads them travel with him.", "Deployment", true] call _add;
["earthworks_set_grassRadius", "SLIDER", "Grass-free radius around trenches (m)", "Cuts the grass this far around everything that is dug, for a clear view over the edge. 0 = the grass stays, only the dug ground itself has none.", "Visuals", [0, 100, 0, 0]] call _add;
["earthworks_set_plants", "LIST", "Grass on dug ground", "The map's own grass grows beside trenches and above tunnels, so that they are hidden. On some maps (Livonia) the game draws its grass much darker than ours would be: there the ground stays bare, unless you choose 'Everywhere'. Only where the grass is not cut by the setting above.", "Visuals",
    [[0, 1, 2], ["Off", "Where it matches the map", "Everywhere"], 1], 0] call _add;
["earthworks_set_scroll", "CHECKBOX", "Show actions in the scroll menu", "Turn off if you only want the ACE interaction menu and the keys.", "Visuals", true, 0] call _add;
["earthworks_set_ground", "CHECKBOX", "Blend dug ground into the terrain", "The ground around trenches gets the colours of the map and the ground around it. Off: plain ground textures as before, a little faster with very many trenches in view.", "Visuals", true, 0, { call earthworks_fnc_groundAgain }] call _add;
["earthworks_set_outline", "CHECKBOX", "Show construction outlines", "Yellow lines around unfinished work nearby.", "Unfinished work", true, 0] call _add;
["earthworks_set_label", "CHECKBOX", "Show name and progress above it", "The name and the percentage that float above unfinished work.", "Unfinished work", true, 0] call _add;
["earthworks_set_bar", "CHECKBOX", "Show progress bar while digging", "The bar at the bottom of the screen while you work.", "Unfinished work", true, 0] call _add;
