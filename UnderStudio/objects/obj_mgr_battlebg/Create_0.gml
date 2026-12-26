spr = spr_ui_battle_bg;
idx = 0;
alpha = 1;

drawFunc = function () {
	if (idx != -1)
		draw_sprite_ext(spr, idx, x, y, image_xscale, image_yscale, image_angle, image_blend, alpha);
}