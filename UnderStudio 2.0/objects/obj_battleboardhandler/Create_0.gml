/// @description Initialize

_x			= 320;
_y			= 320;
width		= 283;
height		= 65;
alpha		= 1;
spd			= 15;

borderWidth = 5;

blendBorder	= c_white;
blendBG		= c_black;

top = -1;
bottom = -1;
left = -1;
right = -1;

topSolidInst = noone;
bottomSolidInst = noone;
leftSolidInst = noone;
rightSolidInst = noone;
event_user(0); // Instantiate border solids

/// @description Tweens the battle board position and half-dimensions to new target values.
/// @param {Real} _target_x Target center X coordinate.
/// @param {Real} _target_y Target center Y coordinate.
/// @param {Real} _target_w Target half-width.
/// @param {Real} _target_h Target half-height.
updatePosition = function(_target_x, _target_y, _target_w, _target_h) {
	tween_destroy(id, "_x");
	tween_destroy(id, "_y");
	tween_destroy(id, "width");
	tween_destroy(id, "height");

	execute_tween(id, "_x", _target_x, "linear", round(abs((_target_x - _x) / spd)), false);
	execute_tween(id, "_y", _target_y, "linear", round(abs((_target_y - _y) / spd)), false);
	execute_tween(id, "width", _target_w, "linear", round(abs((_target_w - width) / spd)), false);
	execute_tween(id, "height", _target_h, "linear", round(abs((_target_h - height) / spd)), false);
}