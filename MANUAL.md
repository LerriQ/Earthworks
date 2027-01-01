# Earthworks: manual

*Called **Dig In** until version 3.2. Never load both.*

Squad-style building for Arma 3: engineers open a build wheel, place blueprints, and everybody
helps to dig. On top of that you can dig real trenches. The ground is actually lowered, on any
map, without map edits.

**Needs:** Arma 3 2.18 or newer and CBA_A3. ACE3 is optional. Everyone on a server needs the mod.

## Controls

| What | How |
|---|---|
| Open the build wheel | **Ctrl+B**, or "Build wheel" in the scroll menu (engineers only by default, the server can allow more roles) |
| Pick something | Left click or 1-9. Right click goes back |
| Other versions of it | Where the wheel says "4 versions": the mouse wheel changes them, and R does the same while placing |
| Place a blueprint | Scroll turns it, Ctrl+scroll turns finely, Shift+scroll raises it, F follows the slope, left click places, right click stops |
| Place a trench | At a blue marker the section snaps on. Scroll steps through the free directions, F mirrors a zigzag, bay or MG position |
| Add a net, sandbags, an earth bank or a bridge | **Trench Upgrades** in the wheel: look at a finished section, left click. For sandbags and earth look at the edge where they should go, F takes the other one |
| Join two trenches | **Connect Trenches** in the wheel: click one trench end, look at the other one, scroll for other ways, click |
| Dig / build / repair | **Alt+B** next to a blueprint, or "Dig / build" in the scroll menu. Move to stop |
| Take something down | Look at it and choose "Dismantle" |
| Let your AI squad build | "Order squad to build" in the scroll menu (squad leader) |

With ACE3 the same actions are also in the self-interaction menu (**Ctrl+Windows**) under "Earthworks".
The scroll menu entries can then be switched off in the settings ("Show actions in the scroll menu"), and "Climb out of the trench" as well, if you
have another mod for climbing.

Keys can be changed in Options > Controls > Configure Addons > Earthworks.

## Try it first

Singleplayer > Scenarios > **Earthworks: Training Ground**. Six short tasks show you the wheel,
trenches, a FOB, your AI squad and supply trucks. Afterwards everything stays free to play.

## Trenches

- Trenches need **no FOB and no supplies**, only work.
- Trenches are built from straight sections that meet at **nodes**. While you place one, blue markers
  show every node with room for another section, also in the middle of a line. Aim at a marker, look
  the way you want to go, scroll for the other directions, click.
- Junctions form by themselves: add a section at a right angle to a straight line and it turns into a
  T, one more makes a crossing. Take a section away and it closes again. Corners are hard, in steps
  of 30 degrees, at least 90 degrees between two sections.
- A section that ends at another node is joined to it, so loops close. The two ends do not have to be exactly one section
  apart: within about 1.5 m the trench takes the length that fits. You can plan a whole line first and dig it afterwards.
- **Connect Trenches** joins two trenches that are further apart or do not point at each other (up to 40 m). Click the first
  end, look at the other one: the preview shows the whole connection, with corners where they are needed. Scroll for other
  ways, click to place it, right click to choose another start. The middle of a line works as well as its end. If it says
  that there is no way (too close, a rock, a road, another trench in between), try the next marker of that trench.
- **Zigzag Line** places four sections with 60 degree turns in one click; repeat it at the end of the
  line. The corners stop fragments, a shell in one stretch does not sweep the whole trench.
- Sections: trench (6 m), short trench (4 m), firing bay and MG position (8 m), covered trench, exit
  ramp. The foxhole stands alone. The **Vehicle Pit** comes in two versions: on its own, or **behind a trench**, with a doorway to the
  trench in front of it for crews, supplies and wounded (it starts at a node like any other section, vehicles drive in from the back).
- Every open end gets a ramp by itself, so you can always walk in and out. Exit ramps can be added at
  any node. A closed ring has no open end: add an exit ramp, or use "Climb out of the trench" in the
  scroll menu (it lifts you over the edge you look at; not under a roof).
- The lane in the middle is 1.4 m deep: crouch there and you are fully covered. Step up on the firing
  step at the wall and stand to shoot over the edge. The MG position has a platform for a tripod weapon.
  Tripods that players carry and assemble also belong there, on the bank or on open ground: in the lane
  and on the firing step they do not fit, and the game breaks them.
- Filling a trench in again (Dismantle) puts the ground back exactly as it was.
- The grass stays right up to the trench, and the map's own grass grows above tunnels and hideouts, so that nothing gives them away.
  If you want a clear view over the edge, cut it: setting "Grass-free radius around trenches" (0 to 100 m).
- Trenches can cut **roads**. The road goes on up to the edge. With a **Vehicle Bridge** (Trench Upgrades) players can drive over it. AI drivers go around
  a trench instead. Setting "Trenches can cross roads" forbids it.
- **Slopes** up to 33 degrees (vehicle pits 16, tunnels and hideouts 20). If it is too steep, the message says how steep it is.
- Not possible: on bridges, on very bumpy ground, at the waterline, through or below buildings (their foundations reach deeper than our tunnels).

## Trench Upgrades

Added to a **finished** trench, section by section. They need no FOB and no supplies, only work, and they are dug, dismantled and
repaired like everything else. Before a section can be filled in, take down what hangs on it.

- **Trench Net**: a camouflage net on posts, about 1 m above the ground, with room to stand and shoot below it. It hides you from above,
  also from AI: soldiers of the AI cannot look through it. Bullets and grenades fly through. It is green or sand-coloured, whatever
  fits the ground.
- **Sandbag Parapet**: sandbags on one edge, with wide firing slots where people stand on the firing step (one to three per section).
  They stop rifle and 7.62 machine gun fire, not .50 cal. Each edge has its own; build it on the side that faces the enemy.
- **Earth Bank**: a solid bank of earth on one edge, 0.8 m high and held by boards. It covers your back, and people behind the trench. Nobody can shoot over it
  from the trench, so put it on the side away from the enemy. On each edge there is either earth or sandbags.
- **Vehicle Bridge**: planks on beams over a straight section of 5 m or more. Everything up to a tank can drive across, and soldiers walk below it. It needs the
  whole section: no net, sandbags or earth on the same one.
- Corners and crossings fill themselves in as soon as the sections on both sides have the same (not the bridge).
- They fit the trench in every length, the short trench, the firing bay and the MG position (there a net, and sandbags at the back only:
  the gun needs its field of fire). Not the covered trench, exit ramps and foxholes. Over a **vehicle pit** goes the net, 2.5 to 3 m high, open on all sides:
  vehicles drive in below it and shoot out.
- "Climb out of the trench" also takes you over the sandbags, and up onto the bank of earth.
- **AI** uses the slots: when sandbags are finished, soldiers on that edge move over to them, and "Man the Trenches" puts them there.
- **Eden Editor**: Props > Earthworks > Trench Upgrades. Drop them on a section, sandbags and earth on the edge where they should go. They become ticks in the
  attributes of that section, where you can change them for many sections at once. The right and the left edge are seen along the direction
  of the section.

**Bushes** (Structures in the wheel) hide a position from people and AI: one bush, a row, or low ones that you can shoot over. They are of a kind that suits the
map, need no FOB and can stand anywhere, also on the bank of a trench. Nobody sees through them, bullets pass.

## Hideouts

- They start at a node of a trench. Where there is no trench within reach but a **tunnel**, they start at the node of the tunnel
  instead, without stairs. **F** puts the room on the other side.
- Every hideout with stairs also has a **way out into the tunnels** at the foot of the stairs (the small bulge in the preview shows
  the side). It is closed with earth and boards until somebody digs on: choose **Tunnel** or **Tunnel Connection** and aim at the
  blue marker there. So a Command Post can hang on a trench above and on a tunnel below at the same time.
- **Simple Shelter**: a small dugout of bare earth with two benches and one lamp, for about four people. Only cover from shells and
  drones, nothing else. Needs **no FOB and no supplies**, like a trench.
- **Shelter** (50 supplies): four bunks, a stove and a shelf. Like all the others below it needs a FOB, unless "Simple building"
  is on.
- From above only the first steps of the stairs can be seen, but the ground that was put back has a slightly different
  colour than the terrain on some maps. The roof carries people and tanks.
- Shells on the roof or beside it hurt nobody inside. A grenade in the room does.
- To send AI in, order them (also with Zeus) to the ground above the room. A squad spreads over the places inside.
- It cannot be taken down while somebody is inside.
- **Command Post** (250 supplies): 5 x 5 m with map table, map of the terrain, radio desk, message board, canvas on the walls.
  Eight people can arrive here at once when they travel from the HQ, more stand a little closer.
- **Ammo and Aid Dugout** (200): ammunition on heavy shelves in the first room, use it inside like an ammo crate. Behind it a
  bright room with stretchers; with ACE it counts as a medical facility.
- **Large Bunker** (350): 12 m from node to node with stairs at both ends, so the trench goes on at the other side and people can
  walk through. A tunnel can go on from one of the stairs. Room of round logs with four beds, table and stove, and a side room with a bed, a radio and rifles.
  F puts the rooms on the other side.

## Tunnels

- Wheel > **Underground** > **Tunnel Connection** joins two places below the ground (up to 60 m apart): click a node of a trench, the
  way out of a hideout or the end of a tunnel, look at the other one, scroll for other ways, click. It plans the tunnel, and an
  entrance at every end that is a trench. Dig it like any trench. The easiest way to get a covered way from one place to another.
- By hand: **Tunnel Entrance** starts at a node of a trench and goes down 2.7 m; on open ground it gets a ramp of its own. From
  its lower end **Tunnel** (6 m) and **Short Tunnel** (4 m) lead on. Corners, T, Y and crossings form by themselves like in the
  trench, an open end gets an earth wall. A tunnel that comes close to another one takes the length that fits.
- The ground above stays: people and vehicles cross it, and from above only the stairs can be seen. While you place a tunnel,
  blue lines on the ground show where the others run. You can also dig on from inside.
- Supplies: 20 per section and entrance, 15 for a short one, needs a FOB like the hideouts, unless "Simple building" is on.
- Tunnels cannot pass under an open trench or closer than about 2 m beside one, nor where rocks or foundations stand in the
  ground, close to the water or on slopes above 15 (entrance) and 20 degrees. There have to be 0.4 m of earth above the roof.
  Below a road or a fence they work, but the road surface above gives way to bare ground there.
- It is dark down there, by day as well: caged lamps on the wall make small pools of light, a cable runs from one to the next.
  They burn by themselves. Shells above do no harm, a grenade inside does.
- AI walks through when it is ordered to a trench on the other side or when its leader stands in the tunnel. An order to a
  place on the ground above a tunnel means the ground.
- It cannot be taken down while somebody is inside. A tunnel that lost its entrances can be entered again: add a Tunnel
  Entrance to one of its ends.

## Deployment Point: from the HQ to a hideout and back

Nobody respawns in a hideout. After dying you respawn at your HQ, rearm, and travel from there to the front.

**Players**
- Look at the board "Deployment Point" and choose **Deploy to a hideout...** (scroll menu, or ACE interaction on the board). The list
  shows every finished **Command Post** of your side with grid, distance and state. Click one, then **Deploy**, or double-click it.
  With only one Command Post the action takes you there directly.
- You leave after 3 seconds. Walk away from the board and you stay.
- The AI soldiers of your group within 15 m come along if you lead them. Vehicles do not. Other players use the board themselves.
- In the Command Post choose **Go back to HQ**. With several boards you get a list again.
- It is blocked in both directions while enemies are within 50 m of the hideout ("Enemy near by"). Prisoners and unconscious enemies
  do not count.
- Unconscious, handcuffed, carried or dragging people cannot travel.
- Your side sees its Command Posts on the map.

**Mission makers and Zeus**
- Eden Editor: Props > **Earthworks > Deployment > Deployment Point**. Put it next to the arsenal, with some free ground in front of it:
  that is where people come back. Zeus finds it in the same place and can move or delete it at any time.
- Attributes of the board: **Who can use it** (default: every side) and **Name** (default: HQ).
- A Command Post you build in the editor is **not** in the players' list, because it may belong to the enemy. Open its attributes and set
  **Players can deploy here** to their side.
- In scripts: `_board setVariable ["earthworks_deploySide", "WEST", true]` ("EAST", "GUER", "CIV", "ANY") and
  `_board setVariable ["earthworks_deployName", "Camp North", true]`.
- Addon options > Earthworks > Deployment: on or off, distance of enemies (0 = never blocked), delay, AI comes along.

## FOBs and supplies

1. Build a **FOB Radio** (wheel > Support). It starts with 600 supplies.
2. Sandbags, HESCO, guns and so on can now be built within 300 m of it.
3. Bring more supplies: every truck carries 1500. Park within 40 m of the radio and choose
   "Unload supplies".
4. Trucks reload at a **Supply Depot** (in Eden: Props > Earthworks > Supplies). Any other object works
   too if you put `this setVariable ["earthworks_depot", true, true];` in its init field.
5. The **HAB** is a respawn point. It is blocked while two or more enemies are within 30 m.
   The mission needs respawn on a custom position with the respawn position menu enabled.

Ready-made positions: under **Sandbags** (prone and covered positions, firing line, strongpoint, sniper hide, MG bunker), under **HESCO** (MG,
GMG, AT and mortar positions, bunker, blast shelter, towers, entry control point, revetments), the observation post, command post and aid station (an
ACE medical facility) under **Structures**. Garrison tools (LAMBS, Zeus Enhanced)
find the places for soldiers in them. AI fight best with a stance set to standing or crouched.

Dismantling returns 80% of the supplies. Enemies can dig your structures down too.

## Settings

Options > Game > Configure Addons > **Earthworks**. In multiplayer the server's values count for everybody: set them on the tab
"Server" (as logged-in admin) or in the server's `cba_settings.sqf`.

**Building system** - how much logistics you want:

| | FOB radio needed | Supplies and trucks | Limits per FOB |
|---|---|---|---|
| Both off (default) | yes | yes | yes |
| **Unlimited supplies in FOBs** | yes | no | yes |
| **Simple building: everything, anywhere** | no | no | no |

With simple building the FOB radio is not in the wheel; a HAB can still be built if you want a respawn point.

**Who can build** - "Engineers", "Engineers and squad leaders", "Everybody" or "Nobody" (for missions with ready-made trenches: the wheel is
switched off, whatever is ticked below; single units can still get it back with `earthworks_canBuild`). On top of that you can tick "Medics too" and
"Explosive specialists too", or write any other role into "More roles", for example `Autorifleman, Team Leader`. It is
compared with the role shown in the lobby and with the type of soldier; a part of the name is enough. Everybody can always
help to dig what somebody else has placed.

**Who can build what** - a rule of its own for every segment of the wheel: "As above", "Engineers", "Everybody" or "Nobody". For example sandbags for everybody and
emplacements only for engineers: then everyone can open the wheel, and sees only what is meant for them. "Nobody" takes a segment out of the wheel. Single things go
into "Leave out of the wheel", by the name the wheel shows: `Mortar Pit, AA Missile`.

**Limits per FOB** - things of the same kind count together: every position with a machine gun is a machine gun, whether nest, bunker or HESCO. You set how many
machine guns (4), grenade launchers (2), AT missiles (2), AA missiles (1) and mortars (2) a FOB can have, 0 = no limit. "Everything else" multiplies the other limits.

**Weapons and looks** - which weapon is built: the class name of any static weapon, one for all or three for BLUFOR, OPFOR and Independent
(`RHS_M2StaticMG_D, rhs_KORD_high_MSV, I_HMG_01_high_F`). Empty = Arma's own. "Other objects" puts anything in the place of anything else, for another era or
climate: `Land_BagFence_Long_F = Land_BagFence_01_long_green_F`. A class that does not exist is ignored and named in the log file.

**Ammo crate** - how many magazines, rockets and grenades count as fully stocked, and what else it hands out: `ACE_fieldDressing : 10, SmokeShellGreen : 1`.

**Rules, FOB, Visuals** - placement reach, build speed, engineer bonus, refunds, AI builders, protection against shells, FOB
radius and spacing, truck load, saving in Antistasi campaigns, the radius without grass (0 = none is cut), grass on dug ground and whether that ground is blended into the terrain.

**Menus** - the entries in the scroll menu, and "Climb out of the trench" in both menus. Everybody decides that alone, unless the server sets it for all.

**Unfinished work** - three switches for a cleaner screen: the yellow outlines, the name and progress that float above it, and the progress bar
while digging. Everybody decides that alone, unless the server sets it for all.

In `cba_settings.sqf` the most important ones are called:

    force earthworks_set_simple = true;                       // build everything anywhere
    force earthworks_set_infinite = true;                     // FOBs with unlimited supplies
    force earthworks_set_role = 0;                            // 0 engineers, 1 and squad leaders, 2 everybody, 3 nobody
    force earthworks_set_roleMedic = true;
    force earthworks_set_roleExplosive = true;
    force earthworks_set_roleNames = "Autorifleman, Team Leader";
    force earthworks_who_Sandbags = 2;                        // 0 as above, 1 engineers, 2 everybody, 3 nobody. Also _Trenches, _Pits, _Hideouts, _Upgrades,
    force earthworks_who_Emplacements = 1;                    //   _Hesco, _Obstacles, _Structures, _Support
    force earthworks_set_leaveOut = "Mortar Pit, AA Missile"; // not in the wheel at all
    force earthworks_set_gunMG = "RHS_M2StaticMG_D";          // also gunGMG, gunAT, gunAA, gunMortar
    force earthworks_set_limMG = 6;                           // machine guns per FOB. Also limGMG, limAT, limAA, limMortar
    force earthworks_set_ammoRifle = 10;                      // also ammoMG, ammoPistol, ammoLauncher, ammoFrag, ammoSmoke
    force earthworks_set_grassRadius = 0;                     // metres without grass around trenches
    force force earthworks_set_outline = false;               // no outlines, for all players
    force force earthworks_set_label = false;                 // no name and progress above unfinished work
    force force earthworks_set_bar = false;                   // no progress bar while digging

## Antistasi campaigns

Everything that is built or begun is saved whenever Antistasi saves the campaign, and is there again when it is loaded: trenches, tunnels, hideouts,
nets, sandbags, bridges, bushes, emplacements, FOBs with their supplies, also what is only half dug. It works with **Antistasi Ultimate** and with the **community
version**, on dedicated servers and when you host yourself. A copied campaign takes its buildings along.

- Nothing has to be set up. The switch is **Rules > Save buildings in Antistasi campaigns** in the addon options.
- What was built before version 3.5 is not in older saves. Play on, build, and let Antistasi save once.
- Guns in our emplacements come back a few seconds after everything else, with full ammunition.
- Ultimate keeps the buildings inside its campaign. The community version cannot do that, so Earthworks keeps a small save of its own beside it. An
  exported campaign does not contain them there.
- This part is a file of its own (`earthworks_antistasi.pbo`). The game only loads it together with Antistasi.

## Good to know

- The digging sound comes from **Gruppe Adler Trenches** if you have that mod loaded. Without it you hear recordings from Arma 3.
- Vanilla sandbags and HESCO are indestructible in Arma 3. Bunkers and towers can be destroyed.
- From the ground the earth around a trench blends in. From the air (drones, helicopters) you can
  see a patch with a slightly different colour on some maps.
- AI soldiers cross dug ground normally and walk into, along and out of trenches when ordered, also
  with waypoints from Zeus. In scripts, give addWaypoint the radius -1: with 0 the game may move a
  waypoint out of the trench. They get in and out of a closed ring as well, and man a weapon in a
  trench when ordered to.
- A squad whose leader stands in a trench spreads out: every soldier takes a place of his own on the firing steps, one to three
  metres apart, and looks over the edge. They keep these places until the leader is about 7 m away. While he walks they follow in a row.
- Several soldiers sent to the same spot take the places around it.
- Give defenders the combat mode "fire at will" (yellow, the default): they step up to the edge, shoot and
  stay. With "engage at will" (red) the game sends them out of the trench to attack. Soldiers told to hold
  their fire stay down in the lane.
- To pin a soldier in a trench (Zeus, scripts) switch off his MOVE ability, not PATH: the mod uses PATH itself.
- Garrison tools (LAMBS, Zeus Enhanced) find places on the firing steps, in hideouts and in tunnels. The soldiers go there, or stand there at
  once, and hold the place like a post until the tool lets them go or their group gets a waypoint. LAMBS fills tunnels and hideouts first.
- Whoever meets an enemy in the trench, or on the last metres to it, stops and fights. His order waits until nobody is in sight any more.
- AI soldiers never build by themselves. Only a player can tell his own squad to help ("Order squad to build"); switch that off
  with the setting "AI squad members can build".
- Trench walls and earth stop bullets; the log roof of the covered trench does too.

## Trenches in the Eden Editor (for mission makers)

Everything is under **Props (F5) > Earthworks**: trenches, shelters, firing positions, HESCO positions, emplacements, wire and
structures. What you place is finished when the mission starts. Nobody has to dig it, and the AI never builds anything.

**Placing trenches**

- Click a trench section onto the ground: the editor digs it open at once, you see exactly what the mission will have.
- Click the next one close to an end or a corner (blue markers show up near the mouse): it joins the node there, in the direction
  you clicked. Corners, T junctions, crossings, ramps and end walls form by themselves, like in the game.
- **Drag** a section near a node and let go: it snaps on. Green lines show where it will go. Drag it further away to take it out.
- **Turn** a section that hangs on a node: it swings around the node. Turn a firing bay or MG position by 180 degrees to have
  its wide side on the other side of the trench.
- **Connect Trenches**: drop it between two trench ends. It turns into the sections that join them, so loops close at any
  distance. When nothing fits, a message says why. The sections are ordinary ones: delete one and the others stay.
- **Tunnels** (under **Underground**) work the same way. From above they cannot be seen, so yellow lines on the ground show where
  they run. **Tunnel Connection**: drop it between two trenches and it turns into both entrances and the tunnel between them.
- **Zigzag Line** places four sections at once. Copy, paste, delete, undo, layers and custom compositions work as usual. Copied
  trenches join a node when one of their ends comes within 2 m of it in a direction that fits.
- A red section with a sign does not fit there, the sign says why (too steep, a road, too close to another trench, ...). It is
  left out of the mission.

**Soldiers**

- Place soldiers in the trench by hand, or select them, right click on one and choose **Earthworks: Man the nearest trench**. Each of
  them takes a free place on the firing step, on the side he is looking to. So turn the group towards the enemy first.
- AI soldiers placed in a trench **hold their posts**: they stand watch, step up and shoot, duck under fire, and do not run after
  their leader or out to attack. As soon as the group gets a waypoint (also from Zeus), it moves off normally. Only "Hold", "Sentry" and
  "Guard" close to them leave everybody at his place, the leader stands at the waypoint.
- To let a soldier move freely, untick **Hold the trench** in his attributes (section "Earthworks").
- LAMBS leaves soldiers with a post alone. When they get a waypoint, LAMBS takes over again.
- In front of players, "Stealth" or a combat mode that holds fire keeps them down in the trench: good for an ambush.

**Emplacements and positions** turn into ordinary objects of the game as soon as you place them, in a layer of their own. You can
move or delete parts, exchange the weapon for one of another mod, and drag a soldier onto the weapon to man it. A tripod weapon
on the platform of an "MG Position" section is anchored when the mission starts.

**In the mission** the trenches are normal Earthworks trenches that belong to nobody: every player can add sections to them and fill
them in. All players and the server need the mod. "Tools > Earthworks > Dig all trenches again" repairs the view if it ever looks wrong.

## Zeus: man the trenches during the game

Send spawned infantry into any finished trench, whoever dug it.

**Right click (Zeus Enhanced):** select a group, or point at one, right click and choose **Man Trench**, then where they shall look:
**Towards the enemy** (the nearest player), one of eight directions, or **All round**. Each of them can be opened further:
heavily occupied (a man every 2 m), normally (5 m) or lightly defended (10 m); without a choice it is like the last time.
- With nothing selected the enemy infantry within 100 m of the mouse goes. (The distance is the one last used in the window.)
- The trench at the mouse is taken, otherwise the one nearest to the soldiers, up to 250 m away.
- **Quick Move** in the same menu has a tick: with it they stand in the trench at once instead of walking. The choice stays until
  you change it, and the window uses it as well.
- "Give up their posts" lets them go. An ordinary waypoint does the same.

**Module (also without Zeus Enhanced):** Modules > **Earthworks > Man the Trenches**. On a soldier it means his group, on the ground the
infantry around that place. A window opens, and arrows in the trench show live who will stand where and look which way:
- **Compass** - where they look. It starts with the direction of the nearest player. ALL = to every side.
- **Spacing** - from heavily occupied to lightly defended. They take the places from the module outwards. If the trench is too
  short, they stand closer together, then use the flanks and a second line, then the next trench.
- **This group / Everybody near** - with sides and radius. It starts with the enemies of the players.
- **Quick Move** - ticked: they stand in the trench at once. Not ticked: they walk, 70 m take about half a minute.
- **Trenches only / Tunnels as well / Tunnels only** - with "as well" every third man goes into the tunnels and hideouts of the system, and more
  of them when the trenches are full. The entries of the right click menu use the choice made here last.

They hold their posts like soldiers placed in the editor (see above) until they get a waypoint. A new order turns the same squad to
another side in some seconds. Crews of vehicles and weapons, prisoners and groups with players in them are left alone. The
places for tripod weapons stay free.

## For mission and mod makers
- Man a trench by script (where you like): `[[units _group, _posASL, 90, 5, 250] call earthworks_fnc_manPlan, false] call earthworks_fnc_manOrder;`
  90 = heading (-1 all round), 5 = metres between two men, 250 = how far away the trench may be, false = on foot (true = at once).
  A sixth value of manPlan is for tunnels and hideouts: 0 = nobody, 1 = every third man (default), 2 = everybody.

- Allow or forbid one unit to use the wheel, whatever the settings say: `_unit setVariable ["earthworks_canBuild", true, true];`
- Give a truck another load: `_truck setVariable ["earthworks_truck", 3000, true];`
- Let any vehicle haul supplies: `_vehicle setVariable ["earthworks_isTruck", true, true];`
- New buildables: add classes to `CfgEarthworks >> Buildables` in your own addon. See
  the classes there in the Config Viewer of the game for every field.
  They appear at the end of their category. `CfgEarthworks >> Wheel` says what the wheel shows, a category of your own gets a segment of its own.

### Changes from version 1.1 that matter for missions

- `TrenchBend22`, `TrenchBend45`, `TrenchBend90`, `TrenchTee` and `TrenchCross` are gone (also as
  `earthworks_trench_*` objects): corners and junctions now form by themselves at the nodes.
- Trench sections are placed with `earthworks_srvRun`; positions come from `earthworks_fnc_trenchPlan`.
- The setting `earthworks_set_grass` no longer exists.

### New in version 3.6

Almost everything here was asked for in the Workshop comments.

- **Your own weapons and limits:** settings for which machine gun, grenade launcher, missile and mortar is built, how many of each kind a FOB can have, who can build
  what, what the wheel leaves out, and when somebody is fully stocked at the ammo crate. All positions with the same kind of weapon share one limit now: 4 machine
  guns, 2 grenade launchers, 2 AT missiles, 1 AA missile, 2 mortars.
- **Vehicle Bridge** over a trench, and **trenches through roads**.
- **Earth Bank:** solid cover for your back and for people behind the trench.
- **Net over the Vehicle Pit**, and a **Vehicle Pit behind a trench** with a doorway between both.
- **Bushes** that suit the map: one, a row, or low ones to shoot over.
- **Steeper ground:** trenches, foxholes, sandbags and obstacles up to 33 degrees (25 before), hideouts 20 (15), vehicle pits 16 (12). On very steep ground the grass no
  longer reaches through the trench wall.
- "Climb out of the trench" can be switched off.
- **Command Post** (Structures): whiteboard, laptop and radio face the people at the table.

### New in version 3.5

- **Antistasi:** what you build is saved together with the campaign and is there again after the server restarts, in **Antistasi Ultimate** and in
  the **community version**. See "Antistasi campaigns" above. Other missions work as before.
- 3.5.1: **higher frame rate near trenches:** the ground around them consists of about half as many pieces (on Livonia a third), and they are the most
  expensive part of a trench system. In a very large test scene (141 sections) the picture rate rose by 17 to 45 percent. It looks the same.
- 3.5.1: **real shadows:** open trenches, covered trenches and foxholes throw shadows now. Until now only hideouts, tunnels and sandbags did.
- 3.5.1: **leaner models:** 46 percent fewer points, rounder posts and logs, and a middle level of detail for hideouts.
- 3.5.1: **slopes:** single trench sections, walls and pieces of ground on a slope could let shots through at their upper end.
- 3.5.2: **trench edges:** along the edge of a trench, above all beside its ramps, people sank into the bank or the wall, looked through the
  earth and were thrown up again. The bank can be walked on up to its very edge now, and the walls beside ramps hold.
- 3.5.2: **falling under the ground:** whoever slid down the ladder of a Bunker Tower that stands over a trench system or a tunnel ended up below
  the grass. The same after a teleport or an explosion. Now you are put back on the ground at once.
- 3.5.2: **garrison tools (LAMBS, Zeus Enhanced):** soldiers they send into a trench or tunnel find the way and stay there. Until now those
  on foot came out again after half a minute. Tunnels have places for them now.
- 3.5.2: **AI on the roof of a hideout:** squads that came from behind it often walked about on top instead of going in.
- 3.5.2: **Man the Trenches** sends every third man into the tunnels and hideouts of the trench system. New choice in the window: trenches only,
  tunnels as well, tunnels only.
- 3.5.3: **tidier build wheel:** 10 categories and 62 entries instead of 11 and 84. Things that only differ a little share one segment: change the version with
  the mouse wheel in the build wheel, or with R while placing. Foxhole and Vehicle Pit are under **Pits**, firing positions under **Sandbags**, HESCO positions under **HESCO**.
- 3.5.3: **vehicles in pits:** vehicles and crates that were placed on dug ground in the editor are set down on the floor, clear of the walls. Until
  now some of them were thrown out of their pit or wrecked when the scenario started.
- 3.5.3: **thermal sights:** dug ground no longer glows by day. It looks as cool as the ground around it.
- 3.5.3: **nobody can build:** new choice for "Who can use the build wheel".
- 3.5.3: **grass that stops bullets:** on Sahrani and Rahmadi (CUP Terrains) the grass beside trenches stopped bullets and hid the enemy from soldiers
  in the trench. It is made of other plants there now, and plants that stop bullets are never used on any map.
- 3.5.3: **filling in a trench:** vehicles, crates, bodies and dropped weapons in it come up with the ground. Until now they stayed in the earth.
- 3.5.3: **Zeus:** if the invisible centre of a section is deleted, the section goes cleanly. Until now its hole stayed for good.
- 3.5.3: **savegames:** after loading one in a freshly started game, blueprints further away can be dug at once.

### New in version 3.4

- **Fights inside trenches:** soldiers who stormed a trench walked past its defenders without shooting. Now they stop and fight.
- **Grass stays:** no bare ring of 25 m around trenches any more, and the map's own grass grows above tunnels and hideouts. Both can be changed in
  the settings. (On Livonia the ground above them stays bare unless you choose "Everywhere": the game draws its grass much darker there.)
- **Other mods that dig** (ALiVE and others): digging near their craters and trenches no longer fills them in.
- **Cleaner screen:** outlines, name and progress, and the progress bar can be switched off one by one.
- **Lighter:** only soldiers near dug ground are looked at, and less often when no player is near. Players only look through sites near by. The
  server sends what changed instead of whole lists, progress every few percent, shovel strokes only to players near by, and the ground goes
  down in 5 steps instead of 9.

### New in version 3.3

- **New name: Earthworks** instead of Dig In, everywhere: mod folder `@Earthworks`, files, menus, settings, classes and functions (`earthworks_...`).
- **Missions made with Dig In keep working.** They run as they are. The editor renames their parts when you open them; save the mission and
  it no longer needs the old names. Everybody needs Earthworks instead of Dig In then.
- **Servers:** load `@Earthworks` instead of `@DigIn` and copy the new key `earthworks.bikey` from its folder `keys`. Settings and keys that
  were changed have to be set once more, because they are stored under the name of the mod (`digin_set_...` is `earthworks_set_...` now).
- If both mods are loaded by mistake, a message says so.
- 3.3.1: new logo, with a simple version of its own for the lists of the editor.
- 3.3.2: junctions, corners and the ends of the firing steps at stairs are no longer blocky: the edges are round, the earth runs out over
  the first stairs, and parts that lie at different angles on a slope meet without a ledge.
- 3.3.2: the ground around trenches turned black, or lost its texture, for a player as soon as another mod closed a screen that it shows on
  an object (a tablet, a display in a vehicle, a slideshow). It is noticed and painted again within about half a second now. Ground textures
  that load slowly, for example right after joining a server, are filled in later as well.

### New in version 3.2

- **Trench Upgrades**: Trench Net and Sandbag Parapet for finished trenches, see above. New models and high-resolution textures of
  their own. Missions from the editor keep working.
- **Ramps**: where the ramp of one trench ends right beside another trench, its flat ground no longer covers a piece of that trench.
- **Shelter**: two small caged lamps on the walls. Shelter and Simple Shelter are slightly brighter than the tunnels.
- **Lamps underground** follow the daylight of the map: on sunny maps everything below the ground was almost black by day.

### New in version 3.1

- **Hideouts and tunnels belong together.** Shelter, Command Post, Ammo and Aid Dugout and Large Bunker have a way out into the tunnels
  at the foot of their stairs. The first three can also be built from a tunnel alone. A trench is preferred where both are near.
  AI walks from a trench through a hideout into the tunnel and up again somewhere else.
- **Simple Shelter**: small dugout for four, only cover, no FOB and no supplies.
- **Darker underground**: little daylight on walls, floors and things below the ground, caged lamps on the walls with small pools
  of light and darkness between them, a cable from lamp to lamp. The rooms are lit a little more than the tunnels.
- **Command Post** 5 m² larger, eight places to arrive.
- **Trenches look dug in a hurry**: lumpy walls with fallen earth at their foot, broken edges, clods on the bank, crooked stakes, a few
  boards or woven branches in place of clean planks, logs and pegs at the firing step, duckboards that are crooked or gone, mud on
  all wood. The ordinary sections come in several looks. Only what is seen has changed: cover, floors and the ways of the AI are
  the same as before.
- Missions from the editor keep working. A Command Post needs half a metre more to two sides now; if something stands right next
  to one, it gets a sign in the editor.

### New in version 3.0.1

- **AI walks smoothly.** In 3.0 a soldier who was being turned stood still for a moment and then jumped ahead, about ten times a
  second. Gone, also for other players on a server.
- Soldiers no longer stop in the boards of the trench wall, and look over the edge when they were sent to a place there.
- A squad sent far along a trench: everybody gets a place of his own. Whoever stands lets others pass before he sets out.

### New in version 3.0

- **Underground:** tunnels with crossings, a covered way from trench to trench in one go, three new hideouts (Command Post, Ammo and
  Aid Dugout, Large Bunker).
- **Deployment Point:** a board for your HQ, players travel from there to a Command Post and back.
- **AI in trenches** walks like the game's own soldiers on open ground, builders keep apart, and nobody lies down in a trench where he
  could not see anything.
- **Looks:** no more boards inside each other, the ground around a trench takes its colours from the map.

### Changes from version 2.0

- The setting `earthworks_set_supplies = false` is now called `earthworks_set_simple = true`.
