class CfgPatches
{
    class earthworks_main
    {
        name = "Earthworks - Trenches, Tunnels & Field Fortifications";
        author = "Earthworks";
        #include "eden_units.hpp"
        weapons[] = {};
        requiredVersion = 2.18; version = "3.6"; versionStr = "3.6.0"; versionAr[] = {3, 6, 0};
        requiredAddons[] = {"earthworks_trenches", "earthworks_anims", "A3_Structures_F_Heli_Ind_Cargo", "cba_main", "cba_xeh", "cba_settings", "cba_keybinding"};
    };
};
class CfgEarthworks
{
    #include "trench_pieces.hpp"
    #include "upgrades.hpp"
    #include "buildables.hpp"
};
#include "ui.hpp"
#include "zeus.hpp"
class CfgFunctions
{
    class earthworks
    {
        tag = "earthworks";
        class core { file = "z\earthworks\addons\main\functions\core"; class aceInit {}; class basis {}; class canBuild {}; class canUseWheel {}; class classInfo {}; class hasTool {}; class isEngineer {}; class listGet {}; class listSend {}; class loadCatalog {}; class mayBuild {}; class partClass {}; class postInit {}; class preInit {}; class rulesRead {}; class settings {}; class toWorld {}; };
        class terrain { file = "z\earthworks\addons\main\functions\terrain"; class applyTerrain {}; class corridorDist {}; class coverCell {}; class digPiece {}; class groundNormal {}; class mergeTiles {}; class tileShapes {}; class origHeight {}; class pieceVertices {}; class showCell {}; class coverRun {}; class updateCover {}; class vertHeight {}; class worldCorridors {}; };
        class ground { file = "z\earthworks\addons\main\functions\ground"; class groundAgain {}; class groundFree {}; class groundInit {}; class groundLost {}; class groundMap {}; class groundName {}; class groundPaint {}; class groundPiece {}; class groundRun {}; class groundTile {}; class heat {}; };
        class grass { file = "z\earthworks\addons\main\functions\grass"; class grassInit {}; class grassKinds {}; class grassPlant {}; class grassUpdate {}; };
        class ai { file = "z\earthworks\addons\main\functions\ai"; class aiAhead {}; class aiBoard {}; class aiClimb {}; class aiClose {}; class aiDist {}; class aiFight {}; class aiGarrison {}; class aiGraph {}; class aiLead {}; class aiMove {}; class aiOver {}; class aiPath {}; class aiPlace {}; class aiPlaces {}; class aiPost {}; class aiPostWalk {}; class aiRelease {}; class aiRepair {}; class aiRoute {}; class aiSeat {}; class aiStep {}; class aiStuck {}; class aiThere {}; class aiTrench {}; class aiWatch {}; class aiWaypoint {}; };
        class trench { file = "z\earthworks\addons\main\functions\trench"; class pointGone {}; class thingsIn {}; class liftThings {}; class backOnFloor {}; class clearGround {}; class climb {}; class climbSpot {}; class connectorWorld {}; class createPiece {}; class fallen {}; class fitLength {}; class floorBelow {}; class footGap {}; class liftUnits {}; class linkCheck {}; class linkFind {}; class linkRoute {}; class linkRules {}; class linkTunnel {}; class linkWays {}; class nodeCreate {}; class nodeDir {}; class nodeFree {}; class nodeGet {}; class nodeLeave {}; class nodeMarks {}; class nodeSet {}; class nodesNear {}; class pieceProps {}; class portEnds {}; class rampCut {}; class rampFit {}; class poseAt {}; class roomPlane {}; class sectionPose {}; class soilTexture {}; class trenchCheck {}; class trenchFoot {}; class trenchPlan {}; class trenchPose {}; class trenchProgress {}; class trenchSpan {}; class tunnelWays {}; class updateNode {}; };
        class build { file = "z\earthworks\addons\main\functions\build"; class placeVersion {}; class aiOrder {}; class aiWork {}; class aiWorkEnd {}; class anchor {}; class linkFrame {}; class nextVersion {}; class placeConfirm {}; class placeEnd {}; class placeFrame {}; class placeGhosts {}; class placeKey {}; class placeMouse {}; class placeWheel {}; class putDown {}; class spaceCheck {}; class siteOverlap {}; class srvLink {}; class srvLoop {}; class srvPart {}; class srvPlace {}; class srvProgress {}; class srvRemove {}; class srvRun {}; class srvWork {}; class startPlacement {}; class strokeFx {}; class strokeSend {}; class workAnim {}; class workStart {}; class workSpot {}; };
        class upgrade { file = "z\earthworks\addons\main\functions\upgrade"; class srvUp {}; class upCap {}; class upChanged {}; class upCheck {}; class upClass {}; class upColour {}; class upDone {}; class upFind {}; class upFrame {}; class upHas {}; class upLoad {}; class upPaint {}; };
        class fob { file = "z\earthworks\addons\main\functions\fob"; class ammoBuilt {}; class checkRules {}; class fobBuilt {}; class fobRemoved {}; class habBuilt {}; class habRemoved {}; class habToggle {}; class isTruck {}; class limit {}; class nearFob {}; class rearm {}; class storeBuilt {}; class srvSupply {}; class supplyTarget {}; class updateMarkers {}; };
        class ui { file = "z\earthworks\addons\main\functions\ui"; class wheelScroll {}; class actionDefs {}; class addActions {}; class draw3D {}; class hideLights {}; class hud {}; class keyDig {}; class keyWheel {}; class notify {}; class openWheel {}; class outline {}; class placeHelp {}; class plant {}; class plantSite {}; class props {}; class scan {}; class siteVisuals {}; class wheelClick {}; class wheelFill {}; class wheelFrame {}; class wheelLoad {}; };
        class eden { file = "z\earthworks\addons\main\functions\eden"; class batchEnd {}; class edenAgain {}; class edenDraw {}; class edenFrame {}; class edenInit {}; class edenLink {}; class edenUp {}; class edenUpDrop {}; class edenMake {}; class edenMan {}; class edenSet {}; class edenSnap {}; class edenSync {}; class edenUnpack {}; class preStart {}; class prePlan {}; class preSync {}; class preUnits {}; class preVehicles {}; };
        class deploy { file = "z\earthworks\addons\main\functions\deploy"; class deployCan {}; class deployChosen {}; class deployFoes {}; class deployFrom {}; class deployIn {}; class deployLoad {}; class deployMove {}; class deployName {}; class deployOpen {}; class deployParty {}; class deployPlaces {}; class deployPress {}; class deployScan {}; class deploySign {}; class deploySigns {}; class deploySites {}; class deployState {}; class deployUpdate {}; class roomPlaces {}; class srvDeploy {}; };
        class zeus { file = "z\earthworks\addons\main\functions\zeus"; class manFind {}; class manFoe {}; class manLeave {}; class manOrder {}; class manPlan {}; class manPost {}; class manRooms {}; class manSides {}; class manSpots {}; class manSystems {}; class zeusCan {}; class zeusDone {}; class zeusDraw {}; class zeusFlip {}; class zeusLoad {}; class zeusModule {}; class zeusOpen {}; class zeusPress {}; class zeusQuick {}; class zeusSay {}; class zeusTick {}; class zeusUpdate {}; class zeusWho {}; };
        class blast { file = "z\earthworks\addons\main\functions\blast"; class blastBoom {}; class blastDamage {}; class blastFactor {}; class blastInit {}; class blastNote {}; class blastPose {}; class blastReach {}; class blastSight {}; class blastWatch {}; class blastWounds {}; };
    };
};
class Extended_PreInit_EventHandlers
{
    class earthworks_main { init = "call earthworks_fnc_preInit"; };
};
class Extended_PostInit_EventHandlers
{
    class earthworks_main { init = "call earthworks_fnc_postInit"; };
};
class CfgFactionClasses { class NO_CATEGORY; class earthworks_modules: NO_CATEGORY { displayName = "Earthworks"; side = 7; priority = 8; }; };
class CfgEditorCategories { class earthworks_category { displayName = "Earthworks"; }; };
class CfgEditorSubcategories
{
    class earthworks_supplies { displayName = "Supplies"; };
    class earthworks_deployment { displayName = "Deployment"; };
    class earthworks_trenches { displayName = "Trenches"; };
    class earthworks_upgrades { displayName = "Trench Upgrades"; };
    class earthworks_hideouts { displayName = "Underground"; };
    class earthworks_positions { displayName = "Firing Positions"; };
    class earthworks_hescopos { displayName = "HESCO Positions"; };
    class earthworks_emplacements { displayName = "Emplacements"; };
    class earthworks_obstacles { displayName = "Obstacles"; };
    class earthworks_structures { displayName = "Structures"; };
};
class CfgVehicles
{
    class Land_Cargo20_military_green_F;
    class earthworks_supply_depot: Land_Cargo20_military_green_F
    {
        author = "Earthworks";
        scope = 2;
        scopeCurator = 2;
        displayName = "Supply Depot (reloads trucks)";
        editorCategory = "earthworks_category";
        editorSubcategory = "earthworks_supplies";
    };
    class Land_MapBoard_F;
    class earthworks_deploy_point: Land_MapBoard_F
    {
        author = "Earthworks";
        scope = 2;
        scopeCurator = 2;
        displayName = "Deployment Point (travel to hideouts)";
        descriptionShort = "Put it down at the HQ, for example next to the arsenal. Players who look at it can travel to every finished hideout of their side with a Command Post, and from there back to this place.";
        editorCategory = "earthworks_category";
        editorSubcategory = "earthworks_deployment";
        editorPreview = "\z\earthworks\addons\main\data\previews\earthworks_deploy_point.jpg";
        icon = "iconObject_1x1";
        hiddenSelectionsTextures[] = {"\z\earthworks\addons\main\data\sign\deploy_co.paa"};
        simulation = "house";           // the board of the game can be pushed over
        destrType = "DestructNo";
        class SimpleObject { eden = 0; };
        class EventHandlers { init = "_this call earthworks_fnc_deploySign"; };
        class Attributes
        {
            class earthworks_signSide
            {
                property = "earthworks_signSide";
                control = "Combo";
                displayName = "Who can use it";
                tooltip = "Every player only sees the hideouts of his own side.";
                typeName = "STRING";
                defaultValue = "'ANY'";
                expression = "if (!is3DEN) then { _this setVariable ['earthworks_deploySide', _value, true] };";
                class Values
                {
                    class any { name = "Every side"; value = "ANY"; };
                    class west { name = "BLUFOR"; value = "WEST"; };
                    class east { name = "OPFOR"; value = "EAST"; };
                    class guer { name = "Independent"; value = "GUER"; };
                    class civ { name = "Civilian"; value = "CIV"; };
                };
            };
            class earthworks_signName
            {
                property = "earthworks_signName";
                control = "Edit";
                displayName = "Name";
                tooltip = "How it is called when players go back, for example Camp North. Empty: HQ";
                typeName = "STRING";
                defaultValue = "''";
                expression = "if (!is3DEN && {_value != ''}) then { _this setVariable ['earthworks_deployName', _value, true] };";
            };
        };
    };
    #include "eden_objects.hpp"
    class Module_F;
    class earthworks_moduleMan: Module_F
    {
        author = "Earthworks";
        scope = 1;
        scopeCurator = 2;
        displayName = "Man the Trenches";
        category = "earthworks_modules";
        icon = "\z\earthworks\addons\main\data\icons\trench_ca.paa";
        portrait = "\z\earthworks\addons\main\data\icons\trench_ca.paa";
        function = "";
        isGlobal = 0;
        isTriggerActivated = 0;
        curatorCanAttach = 1;
        class EventHandlers { init = "_this call earthworks_fnc_zeusModule"; };
    };
};
