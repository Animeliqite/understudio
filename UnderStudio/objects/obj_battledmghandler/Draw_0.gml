/// @description Draw the UI

if (dmgAmount != 0) {
	draw_healthbar(x - barWidth / 2, y - barHeight / 2 + barYOffset, x + barWidth / 2, y + barHeight / 2 + barYOffset, ((hpOld - (dmgAmount * dmgAmountAnim)) / hpMax) * 100, barBackColor, barRemainingColor, barRemainingColor, 0, true, false);
	
	draw_set_font(dmgFont);
	draw_set_color(c_red);
	draw_set_halign(fa_center);
	
	draw_text(x + dmgX, y + dmgY, string(dmgAmount));
	
	draw_set_halign(fa_left);
}
else {
	draw_sprite_ext(spr_ui_battle_dmg_miss, 0, x, y - 32, 1, 1, 0, c_gray, 1);
}