// Only loaded together with Antistasi (Antistasi Ultimate or the community version): saves buildings with the campaign
class CfgPatches
{
    class earthworks_antistasi
    {
        name = "Earthworks - Antistasi";
        author = "Earthworks";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"earthworks_main", "A3A_core"};
        skipWhenMissingDependencies = 1;
    };
};
class CfgFunctions
{
    class earthworks
    {
        class antistasi { file = "z\earthworks\addons\antistasi\functions"; class saveGuns {}; class saveInit {}; class saveOwn {}; class savePack {}; class saveSettings {}; class saveTime {}; class saveUnpack {}; class saveWatch {}; };
    };
};
class Extended_PreInit_EventHandlers { class earthworks_antistasi { init = "call earthworks_fnc_saveSettings"; }; };
class Extended_PostInit_EventHandlers { class earthworks_antistasi { serverInit = "call earthworks_fnc_saveInit"; }; };
