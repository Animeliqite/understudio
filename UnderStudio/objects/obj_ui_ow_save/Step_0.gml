/// @description Handle Undertale-Style Save Menu Input

if (menuCoord < 2) {
	if (BT_LEFT_P || BT_RIGHT_P) {
		menuCoord = (menuCoord == 1) ? 0 : 1;
		sfx_play(snd_menumove);
	}

	if (BT_ENTER_P) {
		if (menuCoord == 0) {
			sfx_play(snd_save);
			save_game(global.saveSlot);
			slotInfo = save_get_slot_info(global.saveSlot);
			menuCoord = 2;
		}
		else {
			if (instance_exists(obj_player)) {
				obj_player.canMove = true;
			}
			instance_destroy();
		}
	}
	else if (BT_SHIFT_P) {
		if (instance_exists(obj_player)) {
			obj_player.canMove = true;
		}
		instance_destroy();
	}
}
else if (BT_ENTER_P || BT_SHIFT_P) {
	if (instance_exists(obj_player)) {
		obj_player.canMove = true;
	}
	instance_destroy();
}