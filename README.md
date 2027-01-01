<p align="center"><img src="pictures/logo.png" width="180" alt="Earthworks logo"></p>

# Earthworks

**Dig real trenches in Arma 3, on any map.** The ground is really lowered: you walk, crouch and fight below the surface, with tunnels and rooms underneath.

### [Get the mod on the Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3866052380)

![Fight from real trenches](pictures/fight.jpg)

## Bugs and ideas

- **[Report a bug](../../issues/new?template=bug_report.yml)**, also if Earthworks clashes with another mod
- **[Suggest something](../../issues/new?template=idea.yml)**
- [See what others have reported](../../issues)

Your report helps most with three things: **what you did, what happened, and which mods you had loaded.**

## What it does

| | |
|---|---|
| ![Dig together](pictures/dig.jpg) | **Dig together.** Open the build wheel with Ctrl+B, place a blueprint and dig it with your squad. |
| ![Nets and sandbags](pictures/nets.jpg) | **Trenches that snap together,** with firing steps, MG positions, camouflage nets, sandbags, earth banks and bridges for vehicles. |
| ![Tunnels](pictures/tunnels.jpg) | **Tunnels and underground rooms:** shelters, an aid dugout, a large bunker and a command post. |
| ![FOB](pictures/fob.jpg) | **FOBs with supplies,** HESCO, gun positions, obstacles and a spawn point. More than 80 things to build. |
| ![Zeus and Eden Editor](pictures/zeus.jpg) | **Made for Zeus and the Eden Editor.** AI soldiers walk into trenches, spread out and fight from the edge. |

## Requirements

- Arma 3 version 2.18 or newer
- [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997)
- In multiplayer, the server and every player need the mod.

ACE3, Zeus Enhanced and LAMBS Danger are optional and work together with Earthworks.

## Manual

Controls, settings, Zeus, the Eden Editor, scripting for mission makers and the list of changes: **[MANUAL.md](MANUAL.md)**

## The code

The scripts and configuration files of the mod are here as open files, so that you can look things up, for example when another mod clashes with
Earthworks. Models, textures, icons and animations are not included, so this is not a version you can play: get the mod
[on the Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3866052380).

| Folder | What is in it |
|---|---|
| [addons/main](addons/main) | The heart of it: build wheel, trenches, terrain, AI, Zeus and Eden Editor. The scripts are in [functions](addons/main/functions) |
| [addons/trenches](addons/trenches), [addons/anims](addons/anims) | Configuration of the models and of the digging animation |
| [addons/ace](addons/ace), [addons/eden](addons/eden) | Extras for ACE3 and the Eden Editor |
| [addons/antistasi](addons/antistasi) | Saves buildings with Antistasi campaigns, only loaded together with Antistasi |
| [addons/missions](addons/missions) | The training mission |
| [addons/oldnames](addons/oldnames) | Keeps missions working that were made when the mod was called Dig In |

## Licence

The code is under the [Arma Public License Share Alike (APL-SA)](https://www.bohemia.net/community/licenses/arma-public-license-share-alike):
you may use, change and share it for Arma, not for money, with credit to LerriQ, and changed versions stay under the same licence.
Models, textures and pictures are not covered, so please ask first. The details are in [LICENSE.md](LICENSE.md).
