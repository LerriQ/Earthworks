#include "shovel.hpp"
class CfgPatches
{
    class earthworks_anims
    {
        name = "Earthworks - Animations";
        author = "Earthworks";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"A3_Anims_F_Config_Sdr"};
    };
};
class CfgFunctions
{
    class earthworks
    {
        tag = "earthworks";
        class digging { file = "z\earthworks\addons\anims\functions"; class digTick {}; };
    };
};
class CfgMovesBasic
{
    class Default;
    class StandBase;
    class Actions
    {
        class CivilStandActions;
        class earthworks_digActions: CivilStandActions
        {
            // keep shovelling until the script, a movement key or a wound ends it. ManPosHealing: with any other value the game
            // tries to draw the selected rifle in every second frame, and hands and view tremble
            upDegree = "ManPosHealing";
            stop = "earthworks_dig"; stopRelaxed = "earthworks_dig"; default = "earthworks_dig"; stand = "earthworks_dig"; Civil = "earthworks_dig";
            turnL = "earthworks_dig"; turnR = "earthworks_dig"; turnLRelaxed = "earthworks_dig"; turnRRelaxed = "earthworks_dig";
            Combat = "earthworks_dig"; weaponOn = "earthworks_dig"; weaponOff = "earthworks_dig"; handGunOn = "earthworks_dig"; binocOn = "earthworks_dig";
            PrimaryWeapon = "earthworks_dig"; SecondaryWeapon = "earthworks_dig"; Binoculars = "earthworks_dig";
            reloadMagazine = ""; throwPrepare = ""; throwGrenade[] = {"", "Gesture"};
            gestureHi[] = {"", "Gesture"}; gestureHiB[] = {"", "Gesture"}; gestureHiC[] = {"", "Gesture"};
            // every way to move first straightens the back and takes the weapon in hand (fn_workAnim corrects it for other weapons)
            WalkF = "earthworks_outRfl"; WalkLF = "earthworks_outRfl"; WalkRF = "earthworks_outRfl"; WalkL = "earthworks_outRfl"; WalkR = "earthworks_outRfl";
            WalkLB = "earthworks_outRfl"; WalkRB = "earthworks_outRfl"; WalkB = "earthworks_outRfl"; PlayerWalkF = "earthworks_outRfl"; PlayerWalkLF = "earthworks_outRfl";
            PlayerWalkRF = "earthworks_outRfl"; PlayerWalkL = "earthworks_outRfl"; PlayerWalkR = "earthworks_outRfl"; PlayerWalkLB = "earthworks_outRfl";
            PlayerWalkRB = "earthworks_outRfl"; PlayerWalkB = "earthworks_outRfl"; SlowF = "earthworks_outRfl"; SlowLF = "earthworks_outRfl"; SlowRF = "earthworks_outRfl";
            SlowL = "earthworks_outRfl"; SlowR = "earthworks_outRfl"; SlowLB = "earthworks_outRfl"; SlowRB = "earthworks_outRfl"; SlowB = "earthworks_outRfl";
            PlayerSlowF = "earthworks_outRfl"; PlayerSlowLF = "earthworks_outRfl"; PlayerSlowRF = "earthworks_outRfl"; PlayerSlowL = "earthworks_outRfl";
            PlayerSlowR = "earthworks_outRfl"; PlayerSlowLB = "earthworks_outRfl"; PlayerSlowRB = "earthworks_outRfl"; PlayerSlowB = "earthworks_outRfl";
            FastF = "earthworks_outRfl"; FastLF = "earthworks_outRfl"; FastRF = "earthworks_outRfl"; FastL = "earthworks_outRfl"; FastR = "earthworks_outRfl";
            FastLB = "earthworks_outRfl"; FastRB = "earthworks_outRfl"; FastB = "earthworks_outRfl"; TactF = "earthworks_outRfl"; TactLF = "earthworks_outRfl";
            TactRF = "earthworks_outRfl"; TactL = "earthworks_outRfl"; TactR = "earthworks_outRfl"; TactLB = "earthworks_outRfl"; TactRB = "earthworks_outRfl";
            TactB = "earthworks_outRfl"; PlayerTactF = "earthworks_outRfl"; PlayerTactLF = "earthworks_outRfl"; PlayerTactRF = "earthworks_outRfl";
            PlayerTactL = "earthworks_outRfl"; PlayerTactR = "earthworks_outRfl"; PlayerTactLB = "earthworks_outRfl"; PlayerTactRB = "earthworks_outRfl";
            PlayerTactB = "earthworks_outRfl"; LimpF = "earthworks_outRfl"; LimpLF = "earthworks_outRfl"; LimpRF = "earthworks_outRfl"; LimpL = "earthworks_outRfl";
            LimpR = "earthworks_outRfl"; LimpLB = "earthworks_outRfl"; LimpRB = "earthworks_outRfl"; LimpB = "earthworks_outRfl"; EvasiveLeft = "earthworks_outRfl";
            EvasiveRight = "earthworks_outRfl"; up = "earthworks_outRfl"; down = "earthworks_outRfl"; PlayerCrouch = "earthworks_outRfl"; PlayerProne = "earthworks_outRfl";
            Crouch = "earthworks_outRfl"; Lying = "earthworks_outRfl"; getOver = "earthworks_outRfl";
            turnSpeed = 0;
            leanRRot = 0; leanRShift = 0; leanLRot = 0; leanLShift = 0;
        };
    };
};
class CfgMovesMaleSdr: CfgMovesBasic
{
    class States
    {
        class AmovPercMstpSnonWnonDnon;
        class AmovPercMstpSrasWrflDnon;
        class AmovPercMstpSrasWpstDnon;
        class AmovPercMstpSrasWlnrDnon;
        class AmovPercMstpSrasWrflDnon_AmovPercMstpSnonWnonDnon;
        class earthworks_dig: AmovPercMstpSnonWnonDnon
        {
            file = "z\earthworks\addons\anims\data\dig.rtm";
            actions = "earthworks_digActions";
            speed = EARTHWORKS_DIG_SPEED;
            looped = 1;
            static = 0;
            relSpeedMin = 1;
            relSpeedMax = 1;
            duty = 0.2;
            variantsPlayer[] = {};
            variantsAI[] = {""};
            useIdles = 0;
            idle = "";
            disableWeapons = 1;
            disableWeaponsLong = 1;
            canPullTrigger = 0;
            canReload = 0;
            enableOptics = 0;
            enableBinocular = 0;
            showWeaponAim = 0;
            limitGunMovement = 0;
            canBlendStep = 0;
            // both hands belong to the shovel: nothing may bend the trunk or the arms on top of the animation
            aiming = "empty";
            aimingBody = "empty";
            leaning = "empty";
            leaningFactorBeg = 0;
            leaningFactorEnd = 0;
            head = "headDefault";
            // first person: the view follows the head of the animation, which keeps one direction all the time (measured: 0 degrees
            // between frames); the player's own look comes on top. Strength -1: the same for every head bob setting
            headBobMode = 1;
            headBobStrength = -1;
            forceAim = 0;
            soundEnabled = 0;
            soundOverride = "";
            interpolationSpeed = 1.1;
            interpolationRestart = 1;
            connectTo[] = {"earthworks_dig", 0.02};
            connectFrom[] = {};
            interpolateFrom[] = {};
            interpolateTo[] =
            {
                "Unconscious", 0.02, "UnconsciousMedicFromUnarmed", 0.2, "earthworks_outRfl", 0.01, "earthworks_outPst", 0.01, "earthworks_outLnr", 0.01, "earthworks_outNon", 0.01,
                "AmovPercMstpSnonWnonDnon_falling", 0.02, "AfalPercMstpSnonWnonDnon", 0.025, "AmovPercMstpSnonWnonDnon_AcinPknlMwlkSnonWnonDb_1", 0.1,
                "Helper_SwitchToCarrynon", 0.2
            };
            ignoreMinPlayTime[] = {"Unconscious"};
        };
        // the way in: bend down and put the foot on the blade in a slow blend, then the loop starts from its beginning.
        // (While two moves are blended, attached things do not sit right in a hand: the shovel comes with the loop)
        class earthworks_ready: earthworks_dig
        {
            file = "z\earthworks\addons\anims\data\ready.rtm";
            speed = 1e+010;
            static = 1;
            interpolateFrom[] = {"AmovPercMstpSnonWnonDnon", 10};
        };
        // rifle on the back: the move of the game, but it can be broken off at once, and it leads on as soon as the rifle hangs.
        // The high costs of the connections keep the game from using these moves for anything else
        class earthworks_sling: AmovPercMstpSrasWrflDnon_AmovPercMstpSnonWnonDnon
        {
            actions = "earthworks_digActions";
            minPlayTime = 0.8;
            ignoreMinPlayTime[] = {"Unconscious", "earthworks_outRfl", "earthworks_outPst", "earthworks_outLnr", "earthworks_outNon"};
            connectFrom[] = {"AmovPercMstpSrasWrflDnon", 5};
            connectTo[] = {"earthworks_ready", 0.01};
            interpolateFrom[] = {};
            interpolateTo[] = {"earthworks_ready", 0.01, "earthworks_outRfl", 0.01, "earthworks_outPst", 0.01, "earthworks_outLnr", 0.01, "earthworks_outNon", 0.01, "Unconscious", 0.02};
        };
        // back to standing, one state for each kind of weapon: the standing poses of the game, only reached in a slower blend.
        // Connected to each other, because a movement key always leads to earthworks_outRfl first
        class earthworks_outRfl: AmovPercMstpSrasWrflDnon
        {
            interpolationSpeed = 1.7;
            variantsPlayer[] = {};
            variantsAI[] = {""};
            connectTo[] = {"AmovPercMstpSrasWrflDnon", 0.02};
            connectFrom[] = {};
            interpolateFrom[] = {"earthworks_outPst", 0.01, "earthworks_outLnr", 0.01, "earthworks_outNon", 0.01};
        };
        class earthworks_outPst: AmovPercMstpSrasWpstDnon
        {
            interpolationSpeed = 1.7;
            variantsPlayer[] = {};
            variantsAI[] = {""};
            connectTo[] = {"AmovPercMstpSrasWpstDnon", 0.02};
            connectFrom[] = {};
            interpolateFrom[] = {"earthworks_outRfl", 0.01, "earthworks_outLnr", 0.01, "earthworks_outNon", 0.01};
        };
        class earthworks_outLnr: AmovPercMstpSrasWlnrDnon
        {
            interpolationSpeed = 1.7;
            variantsPlayer[] = {};
            variantsAI[] = {""};
            connectTo[] = {"AmovPercMstpSrasWlnrDnon", 0.02};
            connectFrom[] = {};
            interpolateFrom[] = {"earthworks_outRfl", 0.01, "earthworks_outPst", 0.01, "earthworks_outNon", 0.01};
        };
        class earthworks_outNon: AmovPercMstpSnonWnonDnon
        {
            interpolationSpeed = 1.7;
            variantsPlayer[] = {};
            variantsAI[] = {""};
            connectTo[] = {"AmovPercMstpSnonWnonDnon", 0.02};
            connectFrom[] = {};
            interpolateFrom[] = {"earthworks_outRfl", 0.01, "earthworks_outPst", 0.01, "earthworks_outLnr", 0.01};
        };
    };
};
