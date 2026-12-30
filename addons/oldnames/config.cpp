// Until version 3.2.2 the mod was called Dig In, and so were its classes. Missions from that time still open and run:
// this addon knows the old names of everything that can stand in a mission. old_names.hpp: tools/gen_oldnames.py
class CfgPatches
{
    class earthworks_oldnames
    {
        name = "Earthworks - missions made with Dig In";
        author = "Earthworks";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"earthworks_main"};
    };
    class digin_main: earthworks_oldnames {};
    class digin_trenches: earthworks_oldnames {};
    class digin_anims: earthworks_oldnames {};
    class digin_eden: earthworks_oldnames {};
};
class CfgFunctions
{
    class earthworks
    {
        class oldnames { file = "z\earthworks\addons\oldnames\functions"; class oldEden {}; class oldVars {}; };
    };
};
class CfgVehicles
{
    #include "old_names.hpp"
};
