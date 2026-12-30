// Only loaded together with ACE medical: our wound handler comes before the one of ACE
class CfgPatches
{
    class earthworks_ace
    {
        name = "Earthworks - ACE medical";
        author = "Earthworks";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"earthworks_main", "ace_medical_damage"};
        skipWhenMissingDependencies = 1;
    };
};
class ACE_Medical_Injuries
{
    class damageTypes
    {
        class woundHandlers
        {
            earthworks_blast = "earthworks_fnc_blastWounds";
        };
    };
};