class RscPicture;
class RscPictureKeepAspect;
class RscStructuredText;
class RscText;
class earthworks_picture: RscPicture { idc = -1; x = 0; y = 0; w = 0; h = 0; };
class earthworks_pictureAspect: RscPictureKeepAspect { idc = -1; x = 0; y = 0; w = 0; h = 0; };
class earthworks_text: RscStructuredText
{
    idc = -1; x = 0; y = 0; w = 0; h = 0;
    size = "0.021 * safeZoneH";
    colorBackground[] = {0,0,0,0};
};
class earthworks_wheel
{
    idd = 94100;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "_this call earthworks_fnc_wheelLoad";
    class controlsBackground
    {
        class Shade: RscText { idc = 1; x = "safeZoneX"; y = "safeZoneY"; w = "safeZoneW"; h = "safeZoneH"; colorBackground[] = {0,0,0,0.45}; };
    };
    class controls
    {
        class Status: earthworks_text { idc = 10; x = "safeZoneX + safeZoneW * 0.25"; y = "safeZoneY + safeZoneH * 0.925"; w = "safeZoneW * 0.5"; h = "safeZoneH * 0.06"; };
    };
};
// the painted ground (functions\ground): shown by tiles as their texture
class earthworks_groundPic: RscPicture { shadow = 0; };
class earthworks_groundTex { idd = -1; movingEnable = 0; enableSimulation = 1; class controlsBackground {}; class controls {}; };
class RscTitles
{
    class earthworks_hud
    {
        idd = -1; duration = 1e6; fadeIn = 0.1; fadeOut = 0.3; movingEnable = 0;
        onLoad = "uiNamespace setVariable ['earthworks_hudDisplay', _this select 0]";
        class controls
        {
            class Title: RscText { idc = 1; style = 2; shadow = 2; x = "safeZoneX + safeZoneW * 0.35"; y = "safeZoneY + safeZoneH * 0.765"; w = "safeZoneW * 0.3"; h = "0.03 * safeZoneH"; sizeEx = "0.024 * safeZoneH"; colorText[] = {1,1,1,1}; };
            class Back: RscText { idc = 2; x = "safeZoneX + safeZoneW * 0.41"; y = "safeZoneY + safeZoneH * 0.80"; w = "safeZoneW * 0.18"; h = "0.012 * safeZoneH"; colorBackground[] = {0,0,0,0.6}; };
            class Bar: Back { idc = 3; w = 0; colorBackground[] = {0.90,0.60,0.15,0.95}; };
        };
    };
    class earthworks_message
    {
        idd = -1; duration = 3; fadeIn = 0.1; fadeOut = 0.5; movingEnable = 0;
        onLoad = "uiNamespace setVariable ['earthworks_msgDisplay', _this select 0]";
        class controls
        {
            class Text: earthworks_text { idc = 1; x = "safeZoneX + safeZoneW * 0.25"; y = "safeZoneY + safeZoneH * 0.70"; w = "safeZoneW * 0.5"; h = "safeZoneH * 0.05"; size = "0.026 * safeZoneH"; };
        };
    };
    class earthworks_help
    {
        idd = -1; duration = 1e6; fadeIn = 0; fadeOut = 0; movingEnable = 0;
        onLoad = "uiNamespace setVariable ['earthworks_helpDisplay', _this select 0]";
        class controls
        {
            class Text: earthworks_text { idc = 1; x = "safeZoneX + safeZoneW * 0.15"; y = "safeZoneY + safeZoneH * 0.83"; w = "safeZoneW * 0.7"; h = "safeZoneH * 0.12"; size = "0.026 * safeZoneH"; };
        };
    };
};
