/* earthworks_fnc_deployCan - can this soldier travel right now? Returns "" or the reason why not. Params: [unit] */
params ["_unit"];
if (!alive _unit || {lifeState _unit == "INCAPACITATED"} || {_unit getVariable ["ACE_isUnconscious", false]}) exitWith { "Nobody can travel in this state" };
if (!isNull objectParent _unit) exitWith { "Vehicles cannot come along" };
if (_unit getVariable ["ace_captives_isHandcuffed", false] || {_unit getVariable ["ace_captives_isSurrendering", false]}) exitWith { "Not with your hands tied" };
if (!isNull attachedTo _unit) exitWith { "Somebody is carrying you" };
if (_unit getVariable ["ace_dragging_isDragging", false] || {_unit getVariable ["ace_dragging_isCarrying", false]}
    || {attachedObjects _unit findIf { _x isKindOf "CAManBase" } >= 0}) exitWith { "Let go of what you carry first" };
""
