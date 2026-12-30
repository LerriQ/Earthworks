// Only the editor needs this addon: events, menu entries and a setting for soldiers. The objects themselves are
// in earthworks_main, a server without the editor's files needs them.
class CfgPatches
{
    class earthworks_eden
    {
        name = "Earthworks - Eden Editor";
        author = "Earthworks";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"earthworks_main", "3DEN"};
    };
};
class Cfg3DEN
{
    class EventHandlers
    {
        class earthworks
        {
            onEditableEntityAdded = "missionNamespace setVariable ['earthworks_edenDirty', true];";
            onEditableEntityRemoved = "missionNamespace setVariable ['earthworks_edenDirty', true];";
            onEntityAttributeChanged = "missionNamespace setVariable ['earthworks_edenDirty', true];";
            onEntityDragged = "missionNamespace setVariable ['earthworks_edenDirty', true];";
            onWorkspacePartSwitch = "missionNamespace setVariable ['earthworks_edenUndo', '']; missionNamespace setVariable ['earthworks_edenDirty', true];";       // intro, outro
            onPaste = "missionNamespace setVariable ['earthworks_edenDirty', true];";
            onUndo = "missionNamespace setVariable ['earthworks_edenUndo', 'Undo']; missionNamespace setVariable ['earthworks_edenDirty', true];";
            onRedo = "missionNamespace setVariable ['earthworks_edenUndo', 'Redo']; missionNamespace setVariable ['earthworks_edenDirty', true];";
            onMissionLoad = "if (!isNil 'earthworks_fnc_edenInit' && {!isNil 'earthworks_preHave'}) then { call earthworks_fnc_edenInit };";
            onMissionPreviewEnd = "if (!isNil 'earthworks_fnc_edenInit' && {!isNil 'earthworks_preHave'}) then { call earthworks_fnc_edenInit };";
        };
    };
    class Object
    {
        class AttributeCategories
        {
            class earthworks_attributes
            {
                displayName = "Earthworks";
                collapsed = 1;
                class Attributes
                {
                    class earthworks_holdPost
                    {
                        property = "earthworks_holdPost";
                        control = "Checkbox";
                        displayName = "Hold the trench";
                        tooltip = "Only for AI soldiers placed in a trench: the soldier stays at his place, steps up to shoot and ducks under fire. He leaves it when his group gets a waypoint somewhere else.";
                        expression = "if (!is3DEN && !_value) then { _this setVariable ['earthworks_noPost', true, true] };";
                        defaultValue = "true";
                        condition = "objectBrain";
                    };
                    // the same from missions made with Dig In (before version 3.3), not shown: earthworks_fnc_oldEden takes it over
                    class digin_holdPost
                    {
                        property = "digin_holdPost";
                        displayName = "Hold the trench (Dig In)";
                        expression = "if (!is3DEN && !_value) then { _this setVariable ['earthworks_noPost', true, true] };";
                        typeName = "BOOL";
                        defaultValue = "true";
                        condition = "objectBrain";
                    };
                };
            };
        };
    };
};
class ctrlMenu;
class ctrlMenuStrip;
class display3DEN
{
    class ContextMenu: ctrlMenu
    {
        class Items
        {
            items[] += {"earthworks_man"};
            class earthworks_man
            {
                text = "Earthworks: Man the nearest trench";
                value = 0;
                conditionShow = "hoverObjectBrain + hoverGroup";
                action = "call earthworks_fnc_edenMan;";
                picture = "\z\earthworks\addons\main\data\icons\trench_ca.paa";
            };
        };
    };
    class Controls
    {
        class MenuStrip: ctrlMenuStrip
        {
            class Items
            {
                class Tools { items[] += {"earthworks_tools"}; };
                class earthworks_tools { text = "Earthworks"; items[] = {"earthworks_toolMan", "earthworks_toolRedo"}; };
                class earthworks_toolMan { text = "Man the nearest trench with the selected soldiers"; action = "call earthworks_fnc_edenMan;"; };
                class earthworks_toolRedo { text = "Dig all trenches again"; action = "call earthworks_fnc_edenAgain;"; };
            };
        };
    };
};