// Inherit the parent event
event_inherited();

global.dialogueInteractedTo = noone;

sfx_play(snd_power);
global.cutsceneOnEnd = function () {
	instance_create_depth(0, 0, 0, obj_ui_ow_save);
}