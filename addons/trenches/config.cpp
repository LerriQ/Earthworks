class CfgPatches
{
	class earthworks_trenches
	{
		name="Earthworks - Trench models";
		author="Earthworks";
		units[]={};
		weapons[]={};
		requiredVersion=2.18;
		requiredAddons[]={"A3_Data_F","A3_Structures_F"};
	};
};
class CfgVehicles
{
	class NonStrategic;
	class earthworks_model_base: NonStrategic
	{
		author="Earthworks";
		scope=1;
		scopeCurator=0;
		displayName="Trench";
		model="\z\earthworks\addons\trenches\models\tile_s0.p3d";
		icon="iconObject_1x1";
		armor=100000;
		destrType="DestructNo";
		cost=0;
		keepHorizontalPlacement=0;
		placement="slope";
		hiddenSelections[]={"camo"};
		hiddenSelectionsTextures[]={"a3\map_data\gdt_strdirt_co.paa"};
	};
	// invisible: marks sites and trench nodes. (Not an invisible helipad: helicopters would come and land on trenches)
	class earthworks_point: NonStrategic
	{
		author="Earthworks";
		scope=1;
		scopeCurator=0;
		displayName="Earthworks marker";
		model="\A3\Weapons_F\empty.p3d";
		icon="iconObject_1x1";
		armor=100000;
		destrType="DestructNo";
		cost=0;
	};
	class earthworks_tile_base: earthworks_model_base{shadow=0;};
	class earthworks_tile_s0: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_s0.p3d";};
	class earthworks_tile_t0: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_t0.p3d";};
	class earthworks_tile_s1: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_s1.p3d";};
	class earthworks_tile_t1: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_t1.p3d";};
	class earthworks_tile_s2: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_s2.p3d";};
	class earthworks_tile_t2: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_t2.p3d";};
	class earthworks_tile_s3: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_s3.p3d";};
	class earthworks_tile_t3: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_t3.p3d";};
	class earthworks_tile_s4: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_s4.p3d";};
	class earthworks_tile_t4: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_t4.p3d";};
	class earthworks_tile_s5: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_s5.p3d";};
	class earthworks_tile_t5: earthworks_tile_base{model="\z\earthworks\addons\trenches\models\tile_t5.p3d";};
	class earthworks_trench_base: earthworks_model_base
	{
		hiddenSelections[]={"camo","soil"};
		hiddenSelectionsTextures[]={"a3\map_data\gdt_strdirt_co.paa","#(argb,8,8,3)color(0.3,0.265,0.22,1.0,CO)"};
		class EventHandlers { class earthworks_ground { init="_this call earthworks_fnc_groundPiece"; }; };
	};
	class earthworks_trench_straight: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_straight.p3d";};
	class earthworks_trench_short: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_short.p3d";};
	class earthworks_trench_bay: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_bay.p3d";};
	class earthworks_trench_gun: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_gun.p3d";};
	class earthworks_trench_covered: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_covered.p3d";};
	class earthworks_trench_exit: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_exit.p3d";};
	class earthworks_trench_ramp: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_ramp.p3d";};
	class earthworks_trench_end: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_end.p3d";};
	class earthworks_trench_foxhole: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_foxhole.p3d";};
	class earthworks_trench_vehicle: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_vehicle.p3d";};
	class earthworks_trench_vehicleT: earthworks_trench_vehicle{model="\z\earthworks\addons\trenches\models\trench_vehicleT.p3d";};
	class earthworks_trench_hub180: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hub180.p3d";};
	class earthworks_trench_hub150: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hub150.p3d";};
	class earthworks_trench_hub120: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hub120.p3d";};
	class earthworks_trench_hub90: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hub90.p3d";};
	class earthworks_trench_hubT: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hubT.p3d";};
	class earthworks_trench_hubY: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hubY.p3d";};
	class earthworks_trench_hubW: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hubW.p3d";};
	class earthworks_trench_hubV: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hubV.p3d";};
	class earthworks_trench_hubX: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_hubX.p3d";};
	// nets and sandbags that are added to a finished section (tools/gen_upgrades.py)
	class earthworks_up_base: earthworks_model_base{displayName="Trench upgrade";hiddenSelections[]={};hiddenSelectionsTextures[]={};};
	class earthworks_up_net_base: earthworks_up_base{displayName="Trench net";hiddenSelections[]={"camo"};hiddenSelectionsTextures[]={"z\earthworks\addons\trenches\data\earthworks_net_ca.paa"};};
	class earthworks_up_par_base: earthworks_up_base{displayName="Sandbag parapet";armor=1000;};
	// (the second texture is the earth, as on the trenches: earthworks_fnc_soilTexture)
	class earthworks_up_bank_base: earthworks_up_base{displayName="Earth bank";armor=3000;class EventHandlers{class earthworks_heat{init="if (!isNil 'earthworks_heatModels') then { earthworks_heatModels pushBackUnique (_this select 0) };";};};hiddenSelections[]={"camo","soil"};hiddenSelectionsTextures[]={"","#(argb,8,8,3)color(0.3,0.265,0.22,1.0,CO)"};};
	class earthworks_up_bridge_base: earthworks_up_base{displayName="Vehicle bridge";armor=3000;class EventHandlers{class earthworks_heat{init="if (!isNil 'earthworks_heatModels') then { earthworks_heatModels pushBackUnique (_this select 0) };";};};hiddenSelections[]={"camo","soil"};hiddenSelectionsTextures[]={"","#(argb,8,8,3)color(0.3,0.265,0.22,1.0,CO)"};};
	// (the plant itself: plants[] in buildables.hpp, earthworks_fnc_plant)
	class earthworks_bush: earthworks_model_base{displayName="Bush";model="\z\earthworks\addons\trenches\models\up_bush.p3d";hiddenSelections[]={};hiddenSelectionsTextures[]={};armor=200;};
	#include "upgrade_models.hpp"
	#include "trench_lengths.hpp"
	#include "tunnel_models.hpp"
	class earthworks_trench_shelter: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_shelter.p3d";};
	class earthworks_trench_shelterM: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_shelterM.p3d";};
	class earthworks_trench_dugout: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_dugout.p3d";};
	class earthworks_trench_dugoutM: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_dugoutM.p3d";};
	class earthworks_trench_command: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_command.p3d";};
	class earthworks_trench_commandM: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_commandM.p3d";};
	class earthworks_trench_store: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_store.p3d";};
	class earthworks_trench_storeM: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_storeM.p3d";};
	class earthworks_trench_bunker: earthworks_trench_base{model="\z\earthworks\addons\trenches\models\trench_bunker.p3d";};
};
