/*
 * earthworks_fnc_blastPose - where a man is right now: [position ASL, height of his helmet, height of his pelvis]
 * Params: unit
 */
[getPosASL _this, (eyePos _this)#2 + 0.1, (_this modelToWorldVisualWorld (_this selectionPosition "pelvis"))#2]